
WITH
-- 1. 获取每台设备历史首次激活时间
first_activation AS (
    SELECT
        "#distinct_id",
        MIN("#event_time") AS first_active_time
    FROM v_event_41
    WHERE "$part_event" = 'active_log'
      AND "node_id" = 10
      AND "#distinct_id" IS NOT NULL
    GROUP BY 1
),

-- 2. 首次激活当天的节点行为
first_day_events AS (
    SELECT
        e."$part_date",
        e."node_id",
        e."node_name",
        e."#distinct_id"
    FROM v_event_41 e
    INNER JOIN first_activation f
        ON e."#distinct_id" = f."#distinct_id"
    WHERE e."$part_event" = 'active_log'
      AND e.${PartDate:date1}
      AND f.first_active_time >= TIMESTAMP '2025-12-19 11:53:00'
      AND e."$part_date" =
          date_format(f.first_active_time, '%Y-%m-%d')
      AND e."#event_time" >= f.first_active_time
),

-- 3. 每日首次激活设备数
activation_total AS (
    SELECT
        "$part_date",
        COUNT(DISTINCT "#distinct_id") AS total_devices
    FROM first_day_events
    WHERE "node_id" = 10
    GROUP BY 1
),

-- 4. 每个节点的首次激活设备数
node_stats AS (
    SELECT
        "$part_date",
        "node_id",
        "node_name",
        COUNT(DISTINCT "#distinct_id") AS device_count
    FROM first_day_events
    GROUP BY 1, 2, 3
)

-- 5. 计算转化率
SELECT
    a."$part_date" AS "日期",
    a."node_id",
    a."node_name",
    a.device_count AS "设备数",
    b.total_devices AS "首次激活设备数",
    ROUND(
        a.device_count * 1.0000
        / NULLIF(b.total_devices, 0),
        4
    ) AS "转化率"
FROM node_stats a
LEFT JOIN activation_total b
    ON a."$part_date" = b."$part_date"
ORDER BY
    a."$part_date",
    a."node_id"
