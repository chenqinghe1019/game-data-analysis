
WITH
-- 1. 全历史扫描首次激活
-- 不添加日期筛选，确保是真正历史首次
first_launch AS (
    SELECT
        "#distinct_id",
        MIN("#event_time") AS first_launch_time

    FROM v_event_44

    WHERE "$part_event" = 'active_log'
      AND "node_id" = 'launch_scene_start'
      AND "#distinct_id" IS NOT NULL

    GROUP BY "#distinct_id"
),

-- 2. 首次激活日期
launch_raw AS (
    SELECT
        "#distinct_id",
        first_launch_time,

        CAST(
            DATE(first_launch_time)
            AS varchar
        ) AS "$part_date"

    FROM first_launch
),

-- 3. 筛选首次激活日期
launch_devices AS (
    SELECT
        "#distinct_id",
        first_launch_time,
        "$part_date"

    FROM launch_raw

    WHERE ${PartDate:date1}
),

-- 4. 每日首次激活设备总数
daily_total AS (
    SELECT
        "$part_date",
        COUNT(DISTINCT "#distinct_id") AS "总数"

    FROM launch_devices

    GROUP BY "$part_date"
),

-- 5. 首次激活当天的其他节点事件
events_raw AS (
    SELECT
        l."$part_date",
        l."#distinct_id",
        l.first_launch_time,

        e."node_id",
        e."#event_time"

    FROM launch_devices l

    INNER JOIN v_event_44 e
        ON l."#distinct_id" = e."#distinct_id"

       AND e."$part_date" = l."$part_date"

       AND e."#event_time" >= l.first_launch_time

    WHERE e."$part_event" = 'active_log'

      AND e."node_id" IS NOT NULL

      AND (
          NOT REGEXP_LIKE(e."node_id", 'Create_role_play')
          OR e."node_id" = 'Create_role_play_10'
      )
),

-- 6. 计算各节点首次触发
events_ranked AS (
    SELECT
        *,

        ROW_NUMBER() OVER (
            PARTITION BY
                "#distinct_id",
                "node_id"
            ORDER BY
                "#event_time" ASC
        ) AS rnk

    FROM events_raw
),

-- 7. 保留原有Selector逻辑
events_filtered AS (
    SELECT *
    FROM events_ranked

    WHERE CASE
        WHEN ${Selector:selector} THEN rnk = 1
        ELSE TRUE
    END
),

-- 8. 每日各节点设备数
node_devices AS (
    SELECT
        "$part_date",
        "node_id",

        COUNT(DISTINCT "#distinct_id") AS "设备数"

    FROM events_filtered

    GROUP BY
        "$part_date",
        "node_id"
)

-- 9. 最终输出
SELECT
    a."$part_date",
    a."node_id",
    a."设备数",

    COALESCE(
        ROUND(
            a."设备数" * 1.0000
            / NULLIF(b."总数", 0),
            4
        ),
        0
    ) AS "转化率",

    b."总数"

FROM node_devices a

LEFT JOIN daily_total b
    ON a."$part_date" = b."$part_date"

ORDER BY
    a."$part_date" DESC,
    a."node_id";
