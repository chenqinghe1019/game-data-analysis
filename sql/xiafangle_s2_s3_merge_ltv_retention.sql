WITH
-- 1. 定义9组指定区服范围
server_groups AS (
    SELECT *
    FROM (
        VALUES
            (1, '1-45',     1,   45),
            (2, '46-121',   46,  121),
            (3, '122-133',  122, 133),
            (4, '134-146',  134, 146),
            (5, '147-299',  147, 299),
            (6, '300-432',  300, 432),
            (7, '433-559',  433, 559),
            (8, '560-825',  560, 825),
            (9, '826-1040', 826, 1040)
    ) AS t(group_order, group_name, region_start, region_end)
),

-- 展开区服分组映射
group_regions AS (
    SELECT
        g.group_order,
        g.group_name,
        r.region_id
    FROM server_groups g
    CROSS JOIN UNNEST(
        SEQUENCE(g.region_start, g.region_end)
    ) AS r(region_id)
),

-- 2. 分赛季识别S2/S3合服事件（沿用原SQL逻辑）
zone_daily AS (
    SELECT
        TRY_CAST(season AS BIGINT) AS season,
        TRY_CAST(zone_id AS BIGINT) AS zone_id,
        DATE("$part_date") AS stat_date,
        MAX(TRY_CAST(region_id AS BIGINT)) AS max_region_id
    FROM ta.v_event_41
    WHERE "$part_date" >= '2026-09-07'
      AND "$part_date" <= CAST(CURRENT_DATE AS VARCHAR)
      AND "$part_event" = 'in_out_log'
      AND TRY_CAST(season AS BIGINT) IN (2, 3)
      AND TRY_CAST(zone_id AS BIGINT) > 0
    GROUP BY 1, 2, 3
),

zone_daily_marked AS (
    SELECT
        *,
        MIN(stat_date) OVER (
            PARTITION BY season, zone_id
        ) AS merge_date
    FROM zone_daily
),

zone_merge AS (
    SELECT
        season,
        zone_id,
        merge_date,
        MAX(
            CASE
                WHEN stat_date <= DATE_ADD('day', 6, merge_date)
                THEN max_region_id
            END
        ) AS max_region_id
    FROM zone_daily_marked
    GROUP BY 1, 2, 3
),

zone_merge_ordered AS (
    SELECT
        *,
        LEAD(zone_id) OVER (
            PARTITION BY season
            ORDER BY zone_id
        ) AS next_zone_id
    FROM zone_merge
),

zone_ranges AS (
    SELECT
        season,
        zone_id,
        merge_date,
        zone_id AS region_start,
        CASE
            WHEN next_zone_id IS NOT NULL THEN next_zone_id - 1
            ELSE GREATEST(zone_id, COALESCE(max_region_id, zone_id))
        END AS region_end
    FROM zone_merge_ordered
),

region_merge_map AS (
    SELECT
        r.region_id,
        MIN(CASE WHEN z.season = 2 THEN z.merge_date END) AS s2_merge_date,
        MIN(CASE WHEN z.season = 3 THEN z.merge_date END) AS s3_merge_date
    FROM zone_ranges z
    CROSS JOIN UNNEST(
        SEQUENCE(z.region_start, z.region_end)
    ) AS r(region_id)
    WHERE r.region_id BETWEEN 1 AND 1040
    GROUP BY 1
),

-- 3. 原始区服开服首日及首日创角人数（沿用原SQL分母口径）
user_create_daily AS (
    SELECT
        TRY_CAST(region_id AS BIGINT) AS region_id,
        DATE(create_role_time) AS create_date,
        COUNT(DISTINCT "#user_id") AS new_user_num
    FROM ta.v_user_41
    WHERE create_role_time IS NOT NULL
      AND TRY_CAST(region_id AS BIGINT) BETWEEN 1 AND 1040
    GROUP BY 1, 2
),

region_first_new AS (
    SELECT
        region_id,
        MIN(create_date) AS first_create_date,
        MIN_BY(new_user_num, create_date) AS new_user_num
    FROM user_create_daily
    GROUP BY 1
),

-- 4. 关联区服分组、开服日期与S2/S3合服天数
region_base AS (
    SELECT
        gr.group_order,
        gr.group_name,
        gr.region_id,
        fn.first_create_date,
        fn.new_user_num,
        rm.s2_merge_date,
        rm.s3_merge_date,
        CASE
            WHEN rm.s2_merge_date IS NOT NULL AND rm.s2_merge_date >= fn.first_create_date
            THEN DATE_DIFF('day', fn.first_create_date, rm.s2_merge_date) + 1
        END AS s2_merge_days,
        CASE
            WHEN rm.s3_merge_date IS NOT NULL AND rm.s3_merge_date >= fn.first_create_date
            THEN DATE_DIFF('day', fn.first_create_date, rm.s3_merge_date) + 1
        END AS s3_merge_days
    FROM group_regions gr
    INNER JOIN region_first_new fn
        ON gr.region_id = fn.region_id
    LEFT JOIN region_merge_map rm
        ON gr.region_id = rm.region_id
),

-- 5. 按9组区服汇总基础信息（不加权，保留各组合服天数范围）
group_summary AS (
    SELECT
        group_order,
        group_name,
        MIN(first_create_date) AS min_create_date,
        MAX(first_create_date) AS max_create_date,
        SUM(new_user_num) AS new_user_num,

        MIN(s2_merge_days) AS s2_min_merge_days,
        MAX(s2_merge_days) AS s2_max_merge_days,
        MIN(s3_merge_days) AS s3_min_merge_days,
        MAX(s3_merge_days) AS s3_max_merge_days,

        -- 该组目前最大可观察到的15天节点
        GREATEST(
            CAST(15 AS BIGINT),
            CAST(
                CEIL((DATE_DIFF('day', MIN(first_create_date), CURRENT_DATE) + 1) / 15.0) * 15
                AS BIGINT
            )
        ) AS max_ltv_days
    FROM region_base
    GROUP BY 1, 2
),

-- 5.1 识别每个区服组在各15天节点上受S2/S3合服影响的区服数（不加权）
group_merge_buckets AS (
    SELECT
        group_order,
        ltv_day,
        MAX(is_s2) AS has_s2_merge,
        MAX(is_s3) AS has_s3_merge
    FROM (
        SELECT
            group_order,
            CAST(CEIL(s2_merge_days / 15.0) * 15 AS BIGINT) AS ltv_day,
            1 AS is_s2,
            0 AS is_s3
        FROM region_base
        WHERE s2_merge_days IS NOT NULL

        UNION ALL

        SELECT
            group_order,
            CAST(CEIL(s3_merge_days / 15.0) * 15 AS BIGINT) AS ltv_day,
            0 AS is_s2,
            1 AS is_s3
        FROM region_base
        WHERE s3_merge_days IS NOT NULL
    ) t
    GROUP BY 1, 2
),

-- 6. 确定事件扫描日期范围
event_bounds AS (
    SELECT
        CAST(MIN(first_create_date) AS VARCHAR) AS min_date,
        CAST(CURRENT_DATE AS VARCHAR) AS max_date
    FROM region_base
),

-- 7. 原始区服每日付费（全区付费）
region_payment_daily AS (
    SELECT
        TRY_CAST(e.region_id AS BIGINT) AS region_id,
        DATE(e."$part_date") AS stat_date,
        SUM(COALESCE(TRY_CAST(e.payment AS DOUBLE), 0) / 100.0) AS payment
    FROM ta.v_event_41 e
    CROSS JOIN event_bounds b
    WHERE e."$part_event" = 'pay_log'
      AND e."$part_date" BETWEEN b.min_date AND b.max_date
      AND TRY_CAST(e.region_id AS BIGINT) BETWEEN 1 AND 1040
    GROUP BY 1, 2
),

-- 8. 原始区服历史付费玩家（记录首次付费日期）
region_paid_users AS (
    SELECT
        TRY_CAST(e.region_id AS BIGINT) AS region_id,
        e."#user_id" AS user_id,
        MIN(DATE(e."$part_date")) AS first_pay_date
    FROM ta.v_event_41 e
    CROSS JOIN event_bounds b
    WHERE e."$part_event" = 'pay_log'
      AND e."$part_date" BETWEEN b.min_date AND b.max_date
      AND TRY_CAST(e.region_id AS BIGINT) BETWEEN 1 AND 1040
      AND COALESCE(TRY_CAST(e.payment AS DOUBLE), 0) > 0
    GROUP BY 1, 2
),

-- 9. 原始区服每日活跃人数 & 剩余活跃付费人数（in_out_log，全区活跃）
region_active_daily AS (
    SELECT
        TRY_CAST(e.region_id AS BIGINT) AS region_id,
        DATE(e."$part_date") AS stat_date,
        COUNT(DISTINCT e."#user_id") AS active_user_num,
        COUNT(DISTINCT CASE WHEN pu.user_id IS NOT NULL THEN e."#user_id" END) AS active_paid_user_num
    FROM ta.v_event_41 e
    CROSS JOIN event_bounds b
    LEFT JOIN region_paid_users pu
        ON TRY_CAST(e.region_id AS BIGINT) = pu.region_id
       AND e."#user_id" = pu.user_id
       AND DATE(e."$part_date") >= pu.first_pay_date
    WHERE e."$part_event" = 'in_out_log'
      AND e."$part_date" BETWEEN b.min_date AND b.max_date
      AND TRY_CAST(e.region_id AS BIGINT) BETWEEN 1 AND 1040
    GROUP BY 1, 2
),

-- 9. 按“区服组 + 生命周期第N天”汇总每日付费
group_payment_by_day AS (
    SELECT
        rb.group_order,
        rb.group_name,
        DATE_DIFF('day', rb.first_create_date, p.stat_date) + 1 AS life_day,
        SUM(p.payment) AS day_payment
    FROM region_base rb
    INNER JOIN region_payment_daily p
        ON rb.region_id = p.region_id
       AND p.stat_date >= rb.first_create_date
    GROUP BY 1, 2, 3
),

-- 11. 按“区服组 + 生命周期第N天”汇总当日活跃人数及剩余活跃付费人数
group_active_by_day AS (
    SELECT
        rb.group_order,
        rb.group_name,
        DATE_DIFF('day', rb.first_create_date, a.stat_date) + 1 AS life_day,
        SUM(a.active_user_num) AS day_active_users,
        SUM(a.active_paid_user_num) AS day_active_paid_users
    FROM region_base rb
    INNER JOIN region_active_daily a
        ON rb.region_id = a.region_id
       AND a.stat_date >= rb.first_create_date
    GROUP BY 1, 2, 3
),

-- 11. 展开生命周期节点：D1, D7, D15, D30, D45 ...
group_nodes AS (
    SELECT
        g.*,
        t.ltv_day,
        CASE
            WHEN DATE_ADD('day', t.ltv_day - 1, g.max_create_date) < CURRENT_DATE
                THEN '成熟'
            ELSE '未成熟'
        END AS maturity_status
    FROM group_summary g
    CROSS JOIN UNNEST(
        ARRAY[CAST(1 AS BIGINT), CAST(7 AS BIGINT)]
        || SEQUENCE(CAST(15 AS BIGINT), g.max_ltv_days, CAST(15 AS BIGINT))
    ) AS t(ltv_day)
),

-- 12. 聚合各节点累计LTV
node_ltv AS (
    SELECT
        n.group_order,
        n.group_name,
        n.min_create_date,
        n.max_create_date,
        n.new_user_num,
        n.s2_min_merge_days,
        n.s2_max_merge_days,
        n.s3_min_merge_days,
        n.s3_max_merge_days,
        n.ltv_day,
        n.maturity_status,
        SUM(COALESCE(p.day_payment, 0)) / NULLIF(n.new_user_num, 0) AS ltv
    FROM group_nodes n
    LEFT JOIN group_payment_by_day p
        ON n.group_order = p.group_order
       AND p.life_day <= n.ltv_day
    GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11
),

-- 14. 关联各节点当日留存（当日活跃人数 / 开服首日创角人数）、剩余活跃付费人数与合服标记
node_metrics AS (
    SELECT
        l.*,
        COALESCE(mb.has_s2_merge, 0) AS has_s2_merge,
        COALESCE(mb.has_s3_merge, 0) AS has_s3_merge,
        COALESCE(a.day_active_users, 0) AS active_users,
        COALESCE(a.day_active_paid_users, 0) AS active_paid_users,
        COALESCE(a.day_active_users, 0) * 1.0000 / NULLIF(l.new_user_num, 0) AS retention_rate
    FROM node_ltv l
    LEFT JOIN group_active_by_day a
        ON l.group_order = a.group_order
       AND a.life_day = l.ltv_day
    LEFT JOIN group_merge_buckets mb
        ON l.group_order = mb.group_order
       AND l.ltv_day = mb.ltv_day
),

-- 14. 计算相对上一个节点的LTV增长倍率与留存倍率
result_base AS (
    SELECT
        *,
        LAG(ltv_day) OVER (
            PARTITION BY group_order
            ORDER BY ltv_day
        ) AS prev_day,
        LAG(ltv) OVER (
            PARTITION BY group_order
            ORDER BY ltv_day
        ) AS prev_ltv,
        LAG(retention_rate) OVER (
            PARTITION BY group_order
            ORDER BY ltv_day
        ) AS prev_retention_rate
    FROM node_metrics
)

-- 15. 最终结果
SELECT
    group_name AS "区服分组",

    CONCAT(
        CAST(min_create_date AS VARCHAR),
        ' ~ ',
        CAST(max_create_date AS VARCHAR)
    ) AS "对应开服区间",

    new_user_num AS "首日创角人数",

    CONCAT(
        'D', CAST(s2_min_merge_days AS VARCHAR),
        '~D', CAST(s2_max_merge_days AS VARCHAR)
    ) AS "S2合服天数范围",

    CONCAT(
        'D', CAST(s3_min_merge_days AS VARCHAR),
        '~D', CAST(s3_max_merge_days AS VARCHAR)
    ) AS "S3合服天数范围",

    CASE
        WHEN has_s2_merge = 1 AND has_s3_merge = 1 THEN 'S2&S3合服区间'
        WHEN has_s2_merge = 1 THEN 'S2合服区间'
        WHEN has_s3_merge = 1 THEN 'S3合服区间'
        ELSE '普通周期'
    END AS "合服标记",

    ltv_day AS "节点",

    ROUND(ltv, 2) AS "LTV",
    ROUND(ltv / NULLIF(prev_ltv, 0), 4) AS "LTV增长倍率",

    ROUND(retention_rate, 4) AS "留存",
    ROUND(retention_rate / NULLIF(prev_retention_rate, 0), 4) AS "留存变化倍率",

    active_users AS "当日活跃人数",
    active_paid_users AS "剩余活跃付费人数",

    maturity_status AS "成熟情况"

FROM result_base

ORDER BY
    group_order,
    ltv_day
