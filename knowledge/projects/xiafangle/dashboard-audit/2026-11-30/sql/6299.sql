WITH
params AS (
    SELECT DATE_ADD(
        'day',
        -1,
        CAST(CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai' AS DATE)
    ) AS mature_end_date
),

slg_batches AS (
    SELECT *
    FROM (
        VALUES
            (1, 1, 146, DATE '2026-11-11'),
            (2, 147, 1040, DATE '2026-11-16')
    ) AS t(batch_id, region_start, region_end, slg_date)
),

slg_groups AS (
    SELECT *
    FROM (
        VALUES
            (1, 1, 1, 45),
            (2, 1, 46, 121),
            (3, 1, 122, 133),
            (4, 1, 134, 146),
            (5, 2, 147, 299),
            (6, 2, 300, 432),
            (7, 2, 433, 559),
            (8, 2, 560, 825),
            (9, 2, 826, 1040)
    ) AS t(group_id, batch_id, region_start, region_end)
),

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

region_first_new AS (
    SELECT
        region_id,
        MIN_BY(new_users, create_date) AS first_new_users
    FROM region_create_daily
    GROUP BY 1
),

group_new AS (
    SELECT
        g.group_id,
        g.batch_id,
        COALESCE(SUM(r.first_new_users), 0) AS first_day_new
    FROM slg_groups g
    LEFT JOIN region_first_new r
      ON r.region_id BETWEEN g.region_start AND g.region_end
    GROUP BY 1, 2
),

cycles AS (
    SELECT
        b.batch_id,
        c.cycle_name,
        c.start_offset,
        LEAST(
            7,
            GREATEST(
                0,
                DATE_DIFF('day', b.slg_date, p.mature_end_date) + 1 - c.start_offset
            )
        ) AS compare_days
    FROM slg_batches b
    CROSS JOIN params p
    CROSS JOIN (
        VALUES ('前后7日', 0), ('前后8-14日', 7)
    ) AS c(cycle_name, start_offset)
),

periods AS (
    SELECT
        c.batch_id,
        c.cycle_name,
        c.compare_days,
        s.period_type,
        CASE
            WHEN s.period_type = '前'
                THEN DATE_ADD('day', -c.start_offset - c.compare_days, b.slg_date)
            ELSE DATE_ADD('day', c.start_offset, b.slg_date)
        END AS start_date,
        CASE
            WHEN s.period_type = '前'
                THEN DATE_ADD('day', -c.start_offset - 1, b.slg_date)
            ELSE DATE_ADD('day', c.start_offset + c.compare_days - 1, b.slg_date)
        END AS end_date
    FROM cycles c
    JOIN slg_batches b
      ON c.batch_id = b.batch_id
    CROSS JOIN (VALUES ('前'), ('后')) AS s(period_type)
),

-- 第 11 组复用第 9 组的区服范围、事件和首日新增基数。
comparison_groups AS (
    SELECT
        g.*,
        g.group_id AS source_group_id,
        CAST(NULL AS DATE) AS shutdown_date
    FROM slg_groups g

    UNION ALL

    SELECT 11, batch_id, region_start, region_end, group_id, DATE '2026-11-17'
    FROM slg_groups
    WHERE group_id = 9
),

-- 关服日落在上线后窗口时，前后各剔除同一窗口位置的一天。
comparison_periods AS (
    SELECT
        g.group_id,
        g.batch_id,
        g.source_group_id,
        p.cycle_name,
        p.period_type,
        p.start_date,
        p.end_date,
        CASE
            WHEN g.shutdown_date BETWEEN af.start_date AND af.end_date
                THEN p.compare_days - 1
            ELSE p.compare_days
        END AS compare_days,
        CASE
            WHEN g.shutdown_date BETWEEN af.start_date AND af.end_date
                THEN DATE_ADD(
                    'day',
                    DATE_DIFF('day', af.start_date, g.shutdown_date),
                    p.start_date
                )
        END AS excluded_date
    FROM comparison_groups g
    JOIN periods p
      ON p.batch_id = g.batch_id
    JOIN periods af
      ON af.batch_id = p.batch_id
     AND af.cycle_name = p.cycle_name
     AND af.period_type = '后'
),

slg_products AS (
    SELECT DISTINCT
        TRY_CAST(product_id AS BIGINT) AS product_id,
        CAST(product_name AS VARCHAR) AS product_name
    FROM ta_ext.product_id_name_41
    WHERE CAST(product_type_two AS VARCHAR) = 'SLG礼包'
      AND product_id IS NOT NULL
      AND product_name IS NOT NULL
),

event_base AS (
    SELECT
        g.group_id,
        g.batch_id,
        CAST(e."$part_date" AS DATE) AS stat_date,
        CAST(e."#user_id" AS VARCHAR) AS uid,
        e."$part_event" AS event_type,
        CASE
            WHEN e."$part_event" = 'pay_log' THEN
                CASE
                    WHEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0) = 0
                        THEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0)
                    ELSE COALESCE(TRY_CAST(e.payment AS DOUBLE), 0)
                END / 100.0
            ELSE CAST(0 AS DOUBLE)
        END AS pay_amount,
        CASE
            WHEN e."$part_event" = 'pay_log' AND sp.product_id IS NOT NULL
                THEN 1
            ELSE 0
        END AS is_slg_gift
    FROM ta.v_event_41 e
    JOIN slg_groups g
      ON TRY_CAST(e.region_id AS BIGINT) BETWEEN g.region_start AND g.region_end
    LEFT JOIN slg_products sp
      ON e."$part_event" = 'pay_log'
     AND TRY_CAST(e.product_id AS BIGINT) = sp.product_id
     AND CAST(e.product_name AS VARCHAR) = sp.product_name
    CROSS JOIN params p
    WHERE e."$part_date" >= '2026-10-28'
      AND e."$part_date" <= CAST(
          LEAST(p.mature_end_date, DATE '2026-11-29') AS VARCHAR
      )
      AND e."$part_event" IN ('in_out_log', 'pay_log')
      AND e.domain = 'release'
      AND e."#user_id" IS NOT NULL
),

user_daily AS (
    SELECT
        group_id,
        batch_id,
        stat_date,
        uid,
        MAX(CASE WHEN event_type = 'in_out_log' THEN 1 ELSE 0 END) AS is_active,
        SUM(pay_amount) AS pay_amount,
        SUM(
            CASE
                WHEN is_slg_gift = 1 AND pay_amount > 0 THEN pay_amount
                ELSE CAST(0 AS DOUBLE)
            END
        ) AS slg_amount
    FROM event_base
    GROUP BY 1, 2, 3, 4
),

period_metrics AS (
    SELECT
        p.group_id,
        p.batch_id,
        p.cycle_name,
        p.period_type,
        p.compare_days,
        COUNT(DISTINCT CASE WHEN d.is_active = 1 THEN d.uid END) AS active_users,
        SUM(CASE WHEN d.is_active = 1 THEN 1 ELSE 0 END) AS active_user_days,
        COUNT(DISTINCT CASE WHEN d.pay_amount > 0 THEN d.uid END) AS paying_users,
        COALESCE(SUM(d.pay_amount), CAST(0 AS DOUBLE)) AS revenue,
        COUNT(DISTINCT CASE WHEN d.slg_amount > 0 THEN d.uid END) AS slg_buyers,
        COALESCE(SUM(d.slg_amount), CAST(0 AS DOUBLE)) AS slg_revenue
    FROM comparison_periods p
    LEFT JOIN user_daily d
      ON p.source_group_id = d.group_id
     AND p.batch_id = d.batch_id
     AND p.compare_days > 0
     AND d.stat_date BETWEEN p.start_date AND p.end_date
     AND (p.excluded_date IS NULL OR d.stat_date <> p.excluded_date)
    GROUP BY 1, 2, 3, 4, 5
),

metric_rows AS (
    SELECT
        g.group_id,
        g.batch_id,
        b.slg_date,
        g.region_start,
        g.region_end,
        bf.cycle_name,
        bf.compare_days,
        g.shutdown_date,
        n.first_day_new,
        m.sort_id,
        m.metric_name,
        m.before_value,
        m.after_value
    FROM comparison_groups g
    JOIN slg_batches b
      ON g.batch_id = b.batch_id
    LEFT JOIN group_new n
      ON g.source_group_id = n.group_id
     AND g.batch_id = n.batch_id
    JOIN period_metrics bf
      ON g.group_id = bf.group_id
     AND bf.period_type = '前'
    JOIN period_metrics af
      ON g.group_id = af.group_id
     AND bf.cycle_name = af.cycle_name
     AND af.period_type = '后'
    CROSS JOIN UNNEST(
        ARRAY[1, 2, 3, 4, 5, 6, 7, 8],
        ARRAY[
            '日均DAU', '付费率', '日均流水', 'ARPU', 'LTV贡献',
            'SLG礼包购买率', 'SLG礼包流水', 'SLG礼包流水占比'
        ],
        ARRAY[
            CAST(bf.active_user_days AS DOUBLE) / NULLIF(bf.compare_days, 0),
            CAST(bf.paying_users AS DOUBLE) / NULLIF(bf.active_users, 0),
            bf.revenue / NULLIF(bf.compare_days, 0),
            bf.revenue / NULLIF(bf.active_users, 0),
            bf.revenue / NULLIF(n.first_day_new, 0),
            CAST(bf.slg_buyers AS DOUBLE) / NULLIF(bf.active_users, 0),
            bf.slg_revenue,
            bf.slg_revenue / NULLIF(bf.revenue, 0)
        ],
        ARRAY[
            CAST(af.active_user_days AS DOUBLE) / NULLIF(af.compare_days, 0),
            CAST(af.paying_users AS DOUBLE) / NULLIF(af.active_users, 0),
            af.revenue / NULLIF(af.compare_days, 0),
            af.revenue / NULLIF(af.active_users, 0),
            af.revenue / NULLIF(n.first_day_new, 0),
            CAST(af.slg_buyers AS DOUBLE) / NULLIF(af.active_users, 0),
            af.slg_revenue,
            af.slg_revenue / NULLIF(af.revenue, 0)
        ]
    ) AS m(sort_id, metric_name, before_value, after_value)
)

SELECT
    batch_id AS "批次",
    group_id AS "合服组",
    slg_date AS "SLG进入日期",
    CONCAT(CAST(region_start AS VARCHAR), '-', CAST(region_end AS VARCHAR))
        AS "合服区服范围",
    first_day_new AS "对应新增人数",
    cycle_name AS "对比周期",
    compare_days AS "前后对比天数",
    metric_name AS "指标",
    CASE WHEN compare_days > 0 THEN CAST(
        ROUND(before_value, CASE WHEN sort_id IN (2, 5, 6, 8) THEN 4 ELSE 2 END)
        AS DECIMAL(18, 4)
    ) END AS "进入前",
    CASE WHEN compare_days > 0 THEN CAST(
        ROUND(after_value, CASE WHEN sort_id IN (2, 5, 6, 8) THEN 4 ELSE 2 END)
        AS DECIMAL(18, 4)
    ) END AS "进入后",
    CASE WHEN compare_days > 0 THEN CAST(
        ROUND(after_value / NULLIF(before_value, 0) - 1, 4)
        AS DECIMAL(18, 4)
    ) END AS "变化率",
    CASE
        WHEN shutdown_date IS NOT NULL THEN '剔除关服日'
        ELSE '原口径'
    END AS "对比口径"
FROM metric_rows
ORDER BY
    group_id,
    CASE WHEN cycle_name = '前后7日' THEN 1 ELSE 2 END,
    sort_id;