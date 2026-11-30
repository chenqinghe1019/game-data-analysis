
WITH
-- 1. 全历史正式服首次激活
first_launch AS (
    SELECT
        CAST("#distinct_id" AS varchar) AS did,
        MIN(DATE("$part_date")) AS first_day,
        MIN("#event_time") AS first_launch_time,
        MIN_BY(
            CAST("#bundle_id" AS varchar),
            "#event_time"
        ) AS bundle_id
    FROM v_event_51
    WHERE "$part_event" = 'Launch'
      AND domain = 'release'
      AND "#distinct_id" IS NOT NULL
    GROUP BY 1
),

-- 2. 首次激活设备群体 + 进游流程版本划分
cohort AS (
    SELECT
        did,
        first_day,
        COALESCE(bundle_id, '未知包体') AS bundle_id,
        CASE
            when first_launch_time >TIMESTAMP '2026-11-19 19:37:20' then '进游流程v3（回退v1）'
            WHEN first_launch_time >
                 TIMESTAMP '2026-11-19 13:18:00'
            THEN '进游流程v2'
            ELSE '进游流程v1'
        END AS flow_version
    FROM (
        SELECT
            did,
            first_day,
            first_launch_time,
            bundle_id,
            CAST(first_day AS varchar) AS "$part_date"
        FROM first_launch
    ) t
    WHERE ${PartDate:date1}
),

-- 3. 关联首次激活当天的漏斗事件
day_events AS (
    SELECT
        c.did,
        c.first_day,
        c.bundle_id,
        c.flow_version,
        e."$part_event" AS event_name
    FROM cohort c
    INNER JOIN v_event_51 e
        ON CAST(e."#distinct_id" AS varchar) = c.did
       AND DATE(e."$part_date") = c.first_day
    WHERE e.domain = 'release'
      AND e."$part_event" IN (
          'Launch',
          'BeginLoading',
          'EndLoading',
          'ShowPrivate',
          'Register',
          'Login',
          'BeginGuideMap',
          'EndGuideMap',
          'EnterHome'
      )
),

-- 4. 按日期、版本、包体汇总设备数
node_stats AS (
    SELECT
        first_day,
        flow_version,
        bundle_id,

        COUNT(DISTINCT IF(
            event_name = 'Launch', did, NULL
        )) AS launch_cnt,

        COUNT(DISTINCT IF(
            event_name = 'BeginLoading', did, NULL
        )) AS begin_loading_cnt,

        COUNT(DISTINCT IF(
            event_name = 'EndLoading', did, NULL
        )) AS end_loading_cnt,

        COUNT(DISTINCT IF(
            event_name = 'ShowPrivate', did, NULL
        )) AS show_private_cnt,

        COUNT(DISTINCT IF(
            event_name = 'Register', did, NULL
        )) AS register_cnt,

        COUNT(DISTINCT IF(
            event_name = 'Login', did, NULL
        )) AS login_cnt,

        COUNT(DISTINCT IF(
            event_name = 'BeginGuideMap', did, NULL
        )) AS begin_guide_cnt,

        COUNT(DISTINCT IF(
            event_name = 'EndGuideMap', did, NULL
        )) AS end_guide_cnt,

        COUNT(DISTINCT IF(
            event_name = 'EnterHome', did, NULL
        )) AS enter_home_cnt

    FROM day_events
    GROUP BY 1, 2, 3
)

-- 5. 最终漏斗结果
SELECT
    1 AS "is_new",
    flow_version AS "进游流程版本",
    bundle_id AS "#bundle_id",
    CAST(first_day AS varchar) AS "$part_date",

    -- 各节点设备数
    launch_cnt AS "Launch",
    begin_loading_cnt AS "BeginLoading",
    end_loading_cnt AS "EndLoading",
    show_private_cnt AS "ShowPrivate",
    register_cnt AS "Register",
    login_cnt AS "Login",
    begin_guide_cnt AS "BeginGuideMap",
    end_guide_cnt AS "EndGuideMap",
    enter_home_cnt AS "EnterHome",

    -- 各节点相对首次激活的转化率
    ROUND(
        launch_cnt * 1.0000 /
        NULLIF(launch_cnt, 0), 4
    ) AS "Launch%",

    ROUND(
        begin_loading_cnt * 1.0000 /
        NULLIF(launch_cnt, 0), 4
    ) AS "BeginLoading%",

    ROUND(
        end_loading_cnt * 1.0000 /
        NULLIF(launch_cnt, 0), 4
    ) AS "EndLoading%",

    ROUND(
        show_private_cnt * 1.0000 /
        NULLIF(launch_cnt, 0), 4
    ) AS "ShowPrivate%",

    ROUND(
        register_cnt * 1.0000 /
        NULLIF(launch_cnt, 0), 4
    ) AS "Register%",

    ROUND(
        login_cnt * 1.0000 /
        NULLIF(launch_cnt, 0), 4
    ) AS "Login%",

    ROUND(
        begin_guide_cnt * 1.0000 /
        NULLIF(launch_cnt, 0), 4
    ) AS "BeginGuideMap%",

    ROUND(
        end_guide_cnt * 1.0000 /
        NULLIF(launch_cnt, 0), 4
    ) AS "EndGuideMap%",

    ROUND(
        enter_home_cnt * 1.0000 /
        NULLIF(launch_cnt, 0), 4
    ) AS "EnterHome%"

FROM node_stats
ORDER BY
    first_day DESC,
    flow_version,
    bundle_id
