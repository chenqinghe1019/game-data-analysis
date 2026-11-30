
WITH
-- 1. SLG开放批次
slg_batches AS (
    SELECT *
    FROM (
        VALUES
            (1, 1, 146, DATE '2026-11-11'),
            (2, 147, 1040, DATE '2026-11-16')
    ) AS t(batch_id, region_start, region_end, slg_date)
),

-- 2. 原始区服每日新增
region_create_daily AS (
    SELECT
        TRY_CAST(region_id AS BIGINT) AS region_id,
        CAST(create_role_time AS DATE) AS create_date,
        COUNT(DISTINCT "#user_id") AS new_users
    FROM ta.v_user_41
    WHERE domain = 'release'
      AND create_role_time IS NOT NULL
      AND "#user_id" IS NOT NULL
      AND TRY_CAST(region_id AS BIGINT) BETWEEN 1 AND 1040
    GROUP BY 1, 2
),

-- 3. 各区服首日新增
region_first_new AS (
    SELECT
        region_id,
        MIN_BY(new_users, create_date) AS first_new_users
    FROM region_create_daily
    GROUP BY 1
),

-- 4. 各SLG批次的新增基数
batch_new AS (
    SELECT
        b.batch_id,
        COALESCE(
            SUM(r.first_new_users), 0
        ) AS first_day_new
    FROM slg_batches b
    LEFT JOIN region_first_new r
      ON r.region_id BETWEEN b.region_start AND b.region_end
    GROUP BY 1
),

-- 5. 统计周期
cycles AS (
    SELECT
        b.batch_id,
        c.cycle_name,
        c.start_offset,

        LEAST(
            7,
            GREATEST(
                0,
                DATE_DIFF('day', b.slg_date, DATE_ADD('day', -1, CAST(CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai' AS DATE)))
                + 1 - c.start_offset
            )
        ) AS compare_days

    FROM slg_batches b
    CROSS JOIN (
        VALUES
            ('前后7日', 0),
            ('前后8-14日', 7)
    ) AS c(cycle_name, start_offset)
),

-- 6. 前后日期范围
periods AS (
    SELECT
        c.batch_id,
        c.cycle_name,
        c.compare_days,
        s.period_type,

        CASE
            WHEN s.period_type = '前'
            THEN DATE_ADD(
                'day',
                -c.start_offset - c.compare_days,
                b.slg_date
            )
            ELSE DATE_ADD(
                'day',
                c.start_offset,
                b.slg_date
            )
        END AS start_date,

        CASE
            WHEN s.period_type = '前'
            THEN DATE_ADD(
                'day',
                -c.start_offset - 1,
                b.slg_date
            )
            ELSE DATE_ADD(
                'day',
                c.start_offset + c.compare_days - 1,
                b.slg_date
            )
        END AS end_date

    FROM cycles c
    JOIN slg_batches b
      ON c.batch_id = b.batch_id

    CROSS JOIN (
        VALUES ('前'), ('后')
    ) AS s(period_type)
),

-- 7. SLG礼包商品配置
slg_products AS (
    SELECT DISTINCT
        TRY_CAST(product_id AS BIGINT) AS product_id,
        CAST(product_name AS VARCHAR) AS product_name
    FROM ta_ext.product_id_name_41
    WHERE CAST(product_type_two AS VARCHAR) = 'SLG礼包'
      AND product_id IS NOT NULL
      AND product_name IS NOT NULL
),

-- 8. 基础活跃及付费事件
event_base AS (
    SELECT
        b.batch_id,
        CAST(e."$part_date" AS DATE) AS stat_date,
        CAST(e."#user_id" AS VARCHAR) AS uid,
        e."$part_event" AS event_type,

        CASE
            WHEN e."$part_event" = 'pay_log'
            THEN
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
                END / 100.0
            ELSE CAST(0 AS DOUBLE)
        END AS pay_amount,

        CASE
            WHEN e."$part_event" = 'pay_log'
             AND sp.product_id IS NOT NULL
            THEN 1 ELSE 0
        END AS is_slg_gift

    FROM ta.v_event_41 e

    INNER JOIN slg_batches b
      ON TRY_CAST(e.region_id AS BIGINT)
         BETWEEN b.region_start AND b.region_end

    LEFT JOIN slg_products sp
      ON e."$part_event" = 'pay_log'
     AND TRY_CAST(e.product_id AS BIGINT) = sp.product_id
     AND CAST(e.product_name AS VARCHAR) = sp.product_name

    WHERE e."$part_date" >= '2026-10-28'
      AND e."$part_date" <= CAST(
          LEAST(DATE_ADD('day', -1, CAST(CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai' AS DATE)), DATE '2026-11-29')
          AS VARCHAR
      )
      AND e."$part_event" IN (
          'in_out_log',
          'pay_log'
      )
      AND e.domain = 'release'
      AND e."#user_id" IS NOT NULL
),

-- 9. 玩家每日聚合
user_daily AS (
    SELECT
        batch_id,
        stat_date,
        uid,

        MAX(
            CASE WHEN event_type = 'in_out_log'
                 THEN 1 ELSE 0 END
        ) AS is_active,

        SUM(pay_amount) AS pay_amount,

        SUM(
            CASE
                WHEN is_slg_gift = 1
                 AND pay_amount > 0
                THEN pay_amount
                ELSE CAST(0 AS DOUBLE)
            END
        ) AS slg_amount

    FROM event_base
    GROUP BY 1, 2, 3
),

-- 10. 按批次、周期、前后分别汇总
period_metrics AS (
    SELECT
        p.batch_id,
        p.cycle_name,
        p.period_type,
        p.compare_days,

        COUNT(DISTINCT CASE
            WHEN d.is_active = 1 THEN d.uid
        END) AS active_users,

        SUM(
            CASE WHEN d.is_active = 1
                 THEN 1 ELSE 0 END
        ) AS active_user_days,

        COUNT(DISTINCT CASE
            WHEN d.pay_amount > 0 THEN d.uid
        END) AS paying_users,

        COALESCE(
            SUM(d.pay_amount),
            CAST(0 AS DOUBLE)
        ) AS revenue,

        COUNT(DISTINCT CASE
            WHEN d.slg_amount > 0 THEN d.uid
        END) AS slg_buyers,

        COALESCE(
            SUM(d.slg_amount),
            CAST(0 AS DOUBLE)
        ) AS slg_revenue

    FROM periods p

    LEFT JOIN user_daily d
      ON d.batch_id = p.batch_id
     AND p.compare_days > 0
     AND d.stat_date BETWEEN
         p.start_date AND p.end_date

    GROUP BY 1, 2, 3, 4
),

-- 11. 核心指标纵向展开
metric_rows AS (
    SELECT
        b.batch_id,
        b.slg_date,
        b.region_start,
        b.region_end,
        c.cycle_name,
        c.compare_days,
        n.first_day_new,

        m.sort_id,
        m.metric_name,
        m.before_value,
        m.after_value

    FROM cycles c

    JOIN slg_batches b
      ON c.batch_id = b.batch_id

    LEFT JOIN batch_new n
      ON c.batch_id = n.batch_id

    LEFT JOIN period_metrics bf
      ON c.batch_id = bf.batch_id
     AND c.cycle_name = bf.cycle_name
     AND bf.period_type = '前'

    LEFT JOIN period_metrics af
      ON c.batch_id = af.batch_id
     AND c.cycle_name = af.cycle_name
     AND af.period_type = '后'

    CROSS JOIN UNNEST(
        ARRAY[1, 2, 3, 4, 5, 6, 7, 8],

        ARRAY[
            '日均DAU',
            '付费率',
            '日均流水',
            'ARPU',
            'LTV贡献',
            'SLG礼包购买率',
            'SLG礼包流水',
            'SLG礼包流水占比'
        ],

        -- 进入前指标
        ARRAY[
            -- 1. 日均DAU
            CAST(bf.active_user_days AS DOUBLE)
                / NULLIF(c.compare_days, 0),

            -- 2. 付费率
            CAST(bf.paying_users AS DOUBLE)
                / NULLIF(bf.active_users, 0),

            -- 3. 日均流水
            bf.revenue
                / NULLIF(c.compare_days, 0),

            -- 4. ARPU
            bf.revenue
                / NULLIF(bf.active_users, 0),

            -- 5. LTV贡献
            bf.revenue
                / NULLIF(n.first_day_new, 0),

            -- 6. SLG礼包购买率
            CAST(bf.slg_buyers AS DOUBLE)
                / NULLIF(bf.active_users, 0),

            -- 7. SLG礼包流水
            bf.slg_revenue,

            -- 8. SLG礼包流水占比
            bf.slg_revenue
                / NULLIF(bf.revenue, 0)
        ],

        -- 进入后指标
        ARRAY[
            -- 1. 日均DAU
            CAST(af.active_user_days AS DOUBLE)
                / NULLIF(c.compare_days, 0),

            -- 2. 付费率
            CAST(af.paying_users AS DOUBLE)
                / NULLIF(af.active_users, 0),

            -- 3. 日均流水
            af.revenue
                / NULLIF(c.compare_days, 0),

            -- 4. ARPU
            af.revenue
                / NULLIF(af.active_users, 0),

            -- 5. LTV贡献
            af.revenue
                / NULLIF(n.first_day_new, 0),

            -- 6. SLG礼包购买率
            CAST(af.slg_buyers AS DOUBLE)
                / NULLIF(af.active_users, 0),

            -- 7. SLG礼包流水
            af.slg_revenue,

            -- 8. SLG礼包流水占比
            af.slg_revenue
                / NULLIF(af.revenue, 0)
        ]
    ) AS m(
        sort_id,
        metric_name,
        before_value,
        after_value
    )
)

-- 12. 最终输出
SELECT
    batch_id AS "批次",

    slg_date AS "SLG进入日期",

    CONCAT(
        CAST(region_start AS VARCHAR),
        '-',
        CAST(region_end AS VARCHAR)
    ) AS "区服范围",

    first_day_new AS "对应新增人数",

    cycle_name AS "对比周期",

    compare_days AS "前后对比天数",

    metric_name AS "指标",

    CASE
        WHEN compare_days = 0 THEN NULL
        ELSE CAST(
            ROUND(
                before_value,
                CASE
                    WHEN sort_id IN (2, 5, 6, 8)
                    THEN 4 ELSE 2
                END
            ) AS DECIMAL(18,4)
        )
    END AS "进入前",

    CASE
        WHEN compare_days = 0 THEN NULL
        ELSE CAST(
            ROUND(
                after_value,
                CASE
                    WHEN sort_id IN (2, 5, 6, 8)
                    THEN 4 ELSE 2
                END
            ) AS DECIMAL(18,4)
        )
    END AS "进入后",

    CASE
        WHEN compare_days = 0 THEN NULL
        ELSE CAST(
            ROUND(
                after_value
                / NULLIF(before_value, 0) - 1,
                4
            ) AS DECIMAL(18,4)
        )
    END AS "变化率"

FROM metric_rows

ORDER BY
    batch_id,
    CASE
        WHEN cycle_name = '前后7日' THEN 1
        ELSE 2
    END,
    sort_id
