WITH
-- 1. 分赛季识别合服事件
zone_daily AS (
    SELECT
        TRY_CAST(e.season AS BIGINT) AS season,
        TRY_CAST(e.zone_id AS BIGINT) AS zone_id,
        CAST(e."$part_date" AS DATE) AS stat_date,

        MAX(
            TRY_CAST(e.region_id AS BIGINT)
        ) AS max_region_id

    FROM ta.v_event_41 e

    WHERE e."$part_date" >= '2026-09-07'
      AND e."$part_date" <= CAST(CURRENT_DATE AS VARCHAR)
      AND e."$part_event" = 'in_out_log'
      AND TRY_CAST(e.season AS BIGINT) IN (2, 3)
      AND TRY_CAST(e.zone_id AS BIGINT) > 0

    GROUP BY 1, 2, 3
),

-- 2. 分赛季获取首次合服日期
zone_daily_marked AS (
    SELECT
        season,
        zone_id,
        stat_date,
        max_region_id,

        MIN(stat_date) OVER (
            PARTITION BY season, zone_id
        ) AS merge_date

    FROM zone_daily
),

-- 3. 合服日期及合服后7日最大原始区服
zone_merge AS (
    SELECT
        season,
        zone_id,
        merge_date,

        MAX(
            CASE
                WHEN stat_date <= DATE_ADD(
                    'day', 6, merge_date
                )
                THEN max_region_id
            END
        ) AS max_region_id

    FROM zone_daily_marked
    GROUP BY 1, 2, 3
),

-- 4. 各赛季独立获取下一个zone_id
zone_merge_ordered AS (
    SELECT
        season,
        zone_id,
        merge_date,
        max_region_id,

        LEAD(zone_id) OVER (
            PARTITION BY season
            ORDER BY zone_id
        ) AS next_zone_id

    FROM zone_merge
),

-- 5. 分赛季确定原始区服范围
zone_ranges AS (
    SELECT
        season,
        zone_id,
        merge_date,
        zone_id AS region_start,

        CASE
            WHEN next_zone_id IS NOT NULL
                THEN next_zone_id - 1
            ELSE GREATEST(
                zone_id,
                COALESCE(max_region_id, zone_id)
            )
        END AS region_end

    FROM zone_merge_ordered
),

-- 6. 原始区服每日新增人数
user_create_daily AS (
    SELECT
        TRY_CAST(u.region_id AS BIGINT) AS region_id,
        CAST(u.create_role_time AS DATE) AS create_date,

        COUNT(
            DISTINCT u."#user_id"
        ) AS new_user_num

    FROM ta.v_user_41 u

    WHERE u.create_role_time IS NOT NULL
      AND TRY_CAST(u.region_id AS BIGINT) IS NOT NULL

    GROUP BY 1, 2
),

-- 7. 原始区服首日新增人数
region_first_new AS (
    SELECT
        region_id,

        MIN_BY(
            new_user_num,
            create_date
        ) AS first_day_new_num

    FROM user_create_daily
    GROUP BY 1
),

-- 8. 分赛季合服批次基础信息
merge_base AS (
    SELECT
        z.season,
        z.zone_id,
        z.merge_date,
        z.region_start,
        z.region_end,

        COALESCE(
            SUM(r.first_day_new_num), 0
        ) AS first_day_new_num,

        LEAST(
            7,
            GREATEST(
                DATE_DIFF(
                    'day',
                    z.merge_date,
                    CURRENT_DATE
                ) + 1,
                0
            )
        ) AS actual_days,

        CAST(
            z.merge_date AS VARCHAR
        ) AS start_date,

        CAST(
            LEAST(
                DATE_ADD('day', 6, z.merge_date),
                CURRENT_DATE
            ) AS VARCHAR
        ) AS end_date

    FROM zone_ranges z

    LEFT JOIN region_first_new r
      ON r.region_id BETWEEN
         z.region_start AND z.region_end

    GROUP BY 1, 2, 3, 4, 5
),

-- 9. 展开原始区服映射
-- 将付费事件的范围JOIN改为等值JOIN
region_map AS (
    SELECT
        b.season,
        b.zone_id,
        b.merge_date,
        b.region_start,
        b.region_end,
        b.first_day_new_num,
        b.actual_days,
        b.start_date,
        b.end_date,
        r.region_id

    FROM merge_base b

    CROSS JOIN UNNEST(
        SEQUENCE(
            b.region_start,
            b.region_end
        )
    ) AS r(region_id)
),

-- 10. 商品分类维表
product_config AS (
    SELECT
        TRY_CAST(product_id AS BIGINT) AS product_id,
        CAST(product_name AS VARCHAR) AS product_name,

        MAX(
            CAST(product_type_one AS VARCHAR)
        ) AS product_type_one,

        MAX(
            CAST(product_type_two AS VARCHAR)
        ) AS product_type_two

    FROM ta_ext.product_id_name_41

    WHERE product_id IS NOT NULL
      AND product_name IS NOT NULL

    GROUP BY 1, 2
),

-- 11. 付费事件基础数据
-- payment为0时取token_payment
pay_base AS (
    SELECT
        e."$part_date" AS stat_date,
        TRY_CAST(e.region_id AS BIGINT) AS region_id,
        e."#user_id",

        TRY_CAST(e.product_id AS BIGINT) AS product_id,
        CAST(e.product_name AS VARCHAR) AS product_name,

        CASE
            WHEN COALESCE(
                TRY_CAST(e.payment AS DOUBLE), 0
            ) = 0

            THEN COALESCE(
                TRY_CAST(e.token_payment AS DOUBLE), 0
            )

            ELSE COALESCE(
                TRY_CAST(e.payment AS DOUBLE), 0
            )
        END / 100.0 AS pay_amount

    FROM ta.v_event_41 e

    WHERE e."$part_date" >= '2026-09-07'
      AND e."$part_date" <= CAST(CURRENT_DATE AS VARCHAR)
      AND e."$part_event" = 'pay_log'
      AND TRY_CAST(e.region_id AS BIGINT) IS NOT NULL

      -- 直充仅保留钻石商品
      AND (
          COALESCE(
              CAST(e.product_type AS VARCHAR), ''
          ) <> '直充'

          OR STRPOS(
              COALESCE(
                  CAST(e.product_name AS VARCHAR), ''
              ),
              '钻石'
          ) > 0
      )
),

-- 12. 匹配合服批次及商品分类
pay_detail AS (
    SELECT
        r.season,
        r.zone_id,
        r.merge_date,
        r.region_start,
        r.region_end,
        r.actual_days,
        r.first_day_new_num,

        p."#user_id",
        p.pay_amount,

        COALESCE(
            cfg.product_type_one,
            '未分类'
        ) AS product_type_one,

        COALESCE(
            cfg.product_type_two,
            '未分类'
        ) AS product_type_two

    FROM pay_base p

    INNER JOIN region_map r
      ON p.region_id = r.region_id
     AND p.stat_date BETWEEN
         r.start_date AND r.end_date

    LEFT JOIN product_config cfg
      ON p.product_id = cfg.product_id
     AND p.product_name = cfg.product_name

    WHERE p.pay_amount > 0

      -- 不统计代金券购买
      -- 保留代金券消耗对应的商品购买
      AND COALESCE(
          cfg.product_type_two,
          '未分类'
      ) <> '代金券'
),

-- 13. 分赛季、合服批次、商品分类统计
product_metrics AS (
    SELECT
        season,
        zone_id,
        merge_date,
        region_start,
        region_end,
        actual_days,
        first_day_new_num,
        product_type_one,
        product_type_two,

        COUNT(
            DISTINCT "#user_id"
        ) AS paying_users,

        COUNT(*) AS purchase_times,

        SUM(pay_amount) AS payment_amount

    FROM pay_detail

    GROUP BY
        season,
        zone_id,
        merge_date,
        region_start,
        region_end,
        actual_days,
        first_day_new_num,
        product_type_one,
        product_type_two
),

-- 14. 计算各赛季合服批次总付费金额
product_total AS (
    SELECT
        *,

        SUM(payment_amount) OVER (
            PARTITION BY
                season,
                merge_date,
                zone_id
        ) AS total_payment_amount

    FROM product_metrics
)

-- 15. 最终输出
SELECT
    ROW_NUMBER() OVER (
        ORDER BY
            season,
            merge_date,
            zone_id,
            payment_amount DESC,
            product_type_one,
            product_type_two
    ) AS "序号",

    CONCAT(
        'S',
        CAST(season AS VARCHAR)
    ) AS "赛季",

    merge_date AS "合服日期",

    zone_id AS "zone_id",

    CONCAT(
        CAST(region_start AS VARCHAR),
        '-',
        CAST(region_end AS VARCHAR)
    ) AS "合服区服范围",

    actual_days AS "实际统计天数",

    first_day_new_num AS "对应新增人数",

    product_type_one AS "一级分类",

    product_type_two AS "二级分类",

    paying_users AS "购买人数",

    purchase_times AS "购买次数",

    ROUND(
        payment_amount, 2
    ) AS "付费金额",

    COALESCE(
        ROUND(
            payment_amount * 1.0000
            / NULLIF(total_payment_amount, 0),
            4
        ),
        0
    ) AS "付费金额占比",

    ROUND(
        COALESCE(
            payment_amount * 1.0000
            / NULLIF(paying_users, 0),
            0
        ),
        2
    ) AS "人均付费金额",

    ROUND(
        COALESCE(
            payment_amount * 1.0000
            / NULLIF(first_day_new_num, 0),
            0
        ),
        4
    ) AS "付费项LTV贡献",

    ROUND(
        COALESCE(
            total_payment_amount * 1.0000
            / NULLIF(first_day_new_num, 0),
            0
        ),
        4
    ) AS "合服后7日总LTV"

FROM product_total

ORDER BY
    season,
    merge_date,
    zone_id,
    payment_amount DESC,
    product_type_one,
    product_type_two