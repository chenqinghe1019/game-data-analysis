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

-- 5. 分赛季确定合服区服范围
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

-- 6. 展开区服映射，使用等值JOIN
region_map AS (
    SELECT
        z.season,
        z.merge_date,
        r.region_id,

        CAST(
            DATE_ADD('day', -14, z.merge_date)
            AS VARCHAR
        ) AS start_date,

        CAST(
            DATE_ADD('day', 13, z.merge_date)
            AS VARCHAR
        ) AS end_date

    FROM zone_ranges z

    CROSS JOIN UNNEST(
        SEQUENCE(z.region_start, z.region_end)
    ) AS r(region_id)
),

-- 7. 原始区服每日新增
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

-- 8. 原始区服首日新增人数
region_first_new AS (
    SELECT
        region_id,

        MIN_BY(
            new_user_num,
            create_date
        ) AS new_user_num

    FROM user_create_daily
    GROUP BY 1
),

-- 9. 各赛季合服区间对应新增人数
zone_new AS (
    SELECT
        z.season,
        z.merge_date,
        z.region_start,
        z.region_end,

        COALESCE(
            SUM(r.new_user_num), 0
        ) AS first_day_new_num

    FROM zone_ranges z

    LEFT JOIN region_first_new r
      ON r.region_id BETWEEN
         z.region_start AND z.region_end

    GROUP BY 1, 2, 3, 4
),

-- 10. 赛季及合服日期基础信息
merge_base AS (
    SELECT
        season,
        merge_date,

        ARRAY_JOIN(
            ARRAY_AGG(
                CONCAT(
                    CAST(region_start AS VARCHAR),
                    '-',
                    CAST(region_end AS VARCHAR)
                )
                ORDER BY region_start
            ),
            '、'
        ) AS merge_region_range,

        SUM(first_day_new_num) AS first_day_new_num,

        7 AS before_days,

        LEAST(
            7,
            GREATEST(
                0,
                DATE_DIFF(
                    'day',
                    merge_date,
                    CURRENT_DATE
                ) + 1
            )
        ) AS after_days,

        LEAST(
            7,
            GREATEST(
                0,
                DATE_DIFF(
                    'day',
                    merge_date,
                    CURRENT_DATE
                ) - 6
            )
        ) AS after_814_days

    FROM zone_new
    GROUP BY 1, 2
),

-- 11. 筛选有效区服及统计日期
-- 注意：此处不限制事件本身的season
-- S3合服前的数据可能属于S2
event_filtered AS (
    SELECT
        r.season,
        r.merge_date,
        r.region_id,
        e."#user_id",

        DATE_DIFF(
            'day',
            r.merge_date,
            CAST(e."$part_date" AS DATE)
        ) AS day_offset,

        e."$part_event",
        e.payment

    FROM ta.v_event_41 e

    INNER JOIN region_map r
      ON TRY_CAST(e.region_id AS BIGINT) = r.region_id
     AND e."$part_date" BETWEEN
         r.start_date AND r.end_date

    WHERE e."$part_date" >= '2026-08-24'
      AND e."$part_date" <= CAST(CURRENT_DATE AS VARCHAR)
      AND e."$part_event" IN (
          'in_out_log',
          'pay_log'
      )
),

-- 12. 玩家每日数据聚合
event_region_daily AS (
    SELECT
        season,
        merge_date,
        region_id,
        "#user_id",
        day_offset,

        MAX(
            IF(
                "$part_event" = 'in_out_log',
                1, 0
            )
        ) AS is_active,

        SUM(
            IF(
                "$part_event" = 'pay_log',
                COALESCE(
                    TRY_CAST(payment AS DOUBLE), 0
                ) / 100.0,
                0
            )
        ) AS payment_amount

    FROM event_filtered

    -- 前后8-14日只计算LTV贡献
    -- 无需处理这两个阶段的活跃事件
    WHERE "$part_event" = 'pay_log'
       OR day_offset BETWEEN -7 AND 6

    GROUP BY 1, 2, 3, 4, 5
),

-- 13. 划分统计周期
event_period AS (
    SELECT
        season,
        merge_date,
        "#user_id",
        day_offset,
        is_active,
        payment_amount,

        CASE
            WHEN day_offset BETWEEN -14 AND -8 THEN 1
            WHEN day_offset BETWEEN -7 AND -1 THEN 2
            WHEN day_offset BETWEEN 0 AND 6 THEN 3
            WHEN day_offset BETWEEN 7 AND 13 THEN 4
        END AS period_id

    FROM event_region_daily
),

-- 14. 赛季、合服日期、周期、玩家聚合
period_user AS (
    SELECT
        season,
        merge_date,
        period_id,
        "#user_id",

        COUNT(
            DISTINCT IF(
                is_active = 1,
                day_offset,
                NULL
            )
        ) AS active_days,

        MAX(
            IF(payment_amount > 0, 1, 0)
        ) AS is_paying,

        SUM(payment_amount) AS payment_amount

    FROM event_period
    GROUP BY 1, 2, 3, 4
),

-- 15. 按赛季及合服日期横向汇总
pivot_metrics AS (
    SELECT
        season,
        merge_date,

        -- 合服前7日
        COUNT_IF(
            period_id = 2
            AND "#user_id" IS NOT NULL
            AND active_days > 0
        ) AS before_active_users,

        SUM(
            IF(
                period_id = 2
                AND "#user_id" IS NOT NULL,
                active_days, 0
            )
        ) AS before_active_user_days,

        COUNT_IF(
            period_id = 2
            AND "#user_id" IS NOT NULL
            AND is_paying = 1
        ) AS before_paying_users,

        SUM(
            IF(period_id = 2, payment_amount, 0)
        ) AS before_payment_amount,

        -- 合服后7日
        COUNT_IF(
            period_id = 3
            AND "#user_id" IS NOT NULL
            AND active_days > 0
        ) AS after_active_users,

        SUM(
            IF(
                period_id = 3
                AND "#user_id" IS NOT NULL,
                active_days, 0
            )
        ) AS after_active_user_days,

        COUNT_IF(
            period_id = 3
            AND "#user_id" IS NOT NULL
            AND is_paying = 1
        ) AS after_paying_users,

        SUM(
            IF(period_id = 3, payment_amount, 0)
        ) AS after_payment_amount,

        -- 合服前8-14日
        SUM(
            IF(period_id = 1, payment_amount, 0)
        ) AS before_814_payment,

        -- 合服后8-14日
        SUM(
            IF(period_id = 4, payment_amount, 0)
        ) AS after_814_payment

    FROM period_user
    GROUP BY 1, 2
),

-- 16. 补全没有活跃或付费的合服批次
result_base AS (
    SELECT
        b.season,
        b.merge_date,
        b.merge_region_range,
        b.first_day_new_num,
        b.before_days,
        b.after_days,
        b.after_814_days,

        COALESCE(
            p.before_active_users, 0
        ) AS before_active_users,

        COALESCE(
            p.before_active_user_days, 0
        ) AS before_active_user_days,

        COALESCE(
            p.before_paying_users, 0
        ) AS before_paying_users,

        COALESCE(
            p.before_payment_amount, 0
        ) AS before_payment_amount,

        COALESCE(
            p.after_active_users, 0
        ) AS after_active_users,

        COALESCE(
            p.after_active_user_days, 0
        ) AS after_active_user_days,

        COALESCE(
            p.after_paying_users, 0
        ) AS after_paying_users,

        COALESCE(
            p.after_payment_amount, 0
        ) AS after_payment_amount,

        COALESCE(
            p.before_814_payment, 0
        ) AS before_814_payment,

        COALESCE(
            p.after_814_payment, 0
        ) AS after_814_payment

    FROM merge_base b

    LEFT JOIN pivot_metrics p
      ON b.season = p.season
     AND b.merge_date = p.merge_date
)

-- 17. 最终结果
SELECT
    ROW_NUMBER() OVER (
        ORDER BY season, merge_date
    ) AS "序号",

    CONCAT(
        'S', CAST(season AS VARCHAR)
    ) AS "赛季",

    merge_date AS "合服日期",

    merge_region_range AS "合服区服范围",

    -- 合服前7日
    before_days AS "合服前7日实际统计天数",

    first_day_new_num AS "合服前7日对应新增人数",

    ROUND(
        before_active_user_days * 1.0000
        / NULLIF(before_days, 0),
        2
    ) AS "合服前7日日均DAU",

    before_paying_users AS "合服前7日付费人数",

    COALESCE(
        ROUND(
            before_paying_users * 1.0000
            / NULLIF(before_active_users, 0),
            4
        ), 0
    ) AS "合服前7日付费率",

    ROUND(
        before_payment_amount, 2
    ) AS "合服前7日付费金额",

    ROUND(
        COALESCE(
            before_payment_amount
            / NULLIF(before_active_users, 0),
            0
        ),
        2
    ) AS "合服前7日ARPU",

    ROUND(
        COALESCE(
            before_payment_amount
            / NULLIF(before_paying_users, 0),
            0
        ),
        2
    ) AS "合服前7日ARPPU",

    ROUND(
        COALESCE(
            before_payment_amount
            / NULLIF(first_day_new_num, 0),
            0
        ),
        2
    ) AS "合服前7日LTV贡献",

    -- 合服后7日
    after_days AS "合服后7日实际统计天数",

    first_day_new_num AS "合服后7日对应新增人数",

    ROUND(
        after_active_user_days * 1.0000
        / NULLIF(after_days, 0),
        2
    ) AS "合服后7日日均DAU",

    after_paying_users AS "合服后7日付费人数",

    COALESCE(
        ROUND(
            after_paying_users * 1.0000
            / NULLIF(after_active_users, 0),
            4
        ), 0
    ) AS "合服后7日付费率",

    ROUND(
        after_payment_amount, 2
    ) AS "合服后7日付费金额",

    ROUND(
        COALESCE(
            after_payment_amount
            / NULLIF(after_active_users, 0),
            0
        ),
        2
    ) AS "合服后7日ARPU",

    ROUND(
        COALESCE(
            after_payment_amount
            / NULLIF(after_paying_users, 0),
            0
        ),
        2
    ) AS "合服后7日ARPPU",

    ROUND(
        COALESCE(
            after_payment_amount
            / NULLIF(first_day_new_num, 0),
            0
        ),
        2
    ) AS "合服后7日LTV贡献",

    -- 合服前8-14日
    ROUND(
        COALESCE(
            before_814_payment
            / NULLIF(first_day_new_num, 0),
            0
        ),
        2
    ) AS "合服前8-14日LTV贡献",

    -- 合服后8-14日
    CASE
        WHEN after_814_days = 0 THEN NULL
        ELSE ROUND(
            COALESCE(
                after_814_payment
                / NULLIF(first_day_new_num, 0),
                0
            ),
            2
        )
    END AS "合服后8-14日LTV贡献"

FROM result_base
ORDER BY season, merge_date