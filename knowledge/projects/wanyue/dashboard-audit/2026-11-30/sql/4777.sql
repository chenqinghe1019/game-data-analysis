WITH first_active AS (
    -- 每个设备的全生命周期首次 launch_scene_start
    -- 注意：2026-01-01 建议改成项目上线日期，用来排除老设备
    SELECT
        "#distinct_id",
        min("#event_time") AS first_active_time,
        min_by("$part_date", "#event_time") AS "$part_date"
    FROM ta.v_event_44
    WHERE "$part_event" = 'active_log'
      AND "$part_date" >= '2026-01-01'
      AND "$part_date" <= '2026-06-05'
      AND node_id = 'launch_scene_start'
    GROUP BY
        "#distinct_id"
),

hide_events AS (
    SELECT
        "#distinct_id",
        "#event_time",
        try_cast("#duration" AS double) AS hide_duration
    FROM ta.v_event_44
    WHERE "$part_event" = 'ta_mg_hide'
      AND "$part_date" >= '2026-06-01'
      AND "$part_date" <= '2026-06-05'
),

first_hide_after_active AS (
    -- 首次激活后，第一次触发 ta_mg_hide
    SELECT
        f."#distinct_id",
        f."$part_date",
        f.first_active_time,
        min(h."#event_time") AS first_hide_time,
        min_by(h.hide_duration, h."#event_time") AS first_hide_duration
    FROM first_active f
    JOIN hide_events h
        ON f."#distinct_id" = h."#distinct_id"
       AND h."#event_time" >= f.first_active_time
    GROUP BY
        f."#distinct_id",
        f."$part_date",
        f.first_active_time
),

active_key_events AS (
    SELECT
        "#distinct_id",
        "#event_time",
        node_id
    FROM ta.v_event_44
    WHERE "$part_event" = 'active_log'
      AND "$part_date" >= '2026-06-01'
      AND "$part_date" <= '2026-06-05'
      AND node_id IN (
          'launch_scene_loading_success',
          'login_nebula_success_first',
          'login_game_success_first',
          'Create_role_play_10'
      )
),

node_hit_before_hide AS (
    -- 判断首次激活到首次 ta_mg_hide 之间是否触发过关键节点
    SELECT
        h."#distinct_id",
        h."$part_date",
        h.first_active_time,
        h.first_hide_time,
        h.first_hide_duration,

        min(CASE WHEN a.node_id = 'launch_scene_loading_success' THEN a."#event_time" END) AS launch_scene_loading_success_time,
        min(CASE WHEN a.node_id = 'login_nebula_success_first' THEN a."#event_time" END) AS login_nebula_success_first_time,
        min(CASE WHEN a.node_id = 'login_game_success_first' THEN a."#event_time" END) AS login_game_success_first_time,
        min(CASE WHEN a.node_id = 'Create_role_play_10' THEN a."#event_time" END) AS create_role_play_10_time

    FROM first_hide_after_active h
    LEFT JOIN active_key_events a
        ON h."#distinct_id" = a."#distinct_id"
       AND a."#event_time" >= h.first_active_time
       AND a."#event_time" <= h.first_hide_time
    GROUP BY
        h."#distinct_id",
        h."$part_date",
        h.first_active_time,
        h.first_hide_time,
        h.first_hide_duration
),

result AS (
    SELECT
        "$part_date",
        "#distinct_id",
        first_active_time,
        first_hide_time,
        first_hide_duration,

        date_diff('second', first_active_time, first_hide_time) AS active_to_hide_cost_seconds,

        launch_scene_loading_success_time,
        login_nebula_success_first_time,
        login_game_success_first_time,
        create_role_play_10_time,

        CASE
            WHEN launch_scene_loading_success_time IS NULL THEN '1_触发首次激活_未触发launch_scene_loading_success_但触发ta_mg_hide'
            WHEN login_nebula_success_first_time IS NULL THEN '2_触发首次激活_未触发login_nebula_success_first_但触发ta_mg_hide'
            WHEN login_game_success_first_time IS NULL THEN '3_触发首次激活_未触发login_game_success_first_但触发ta_mg_hide'
            WHEN create_role_play_10_time IS NULL THEN '4_触发首次激活_未触发Create_role_play_10_但触发ta_mg_hide'
        END AS loss_type,

        CASE
            WHEN launch_scene_loading_success_time IS NULL THEN 'launch_scene_loading_success'
            WHEN login_nebula_success_first_time IS NULL THEN 'login_nebula_success_first'
            WHEN login_game_success_first_time IS NULL THEN 'login_game_success_first'
            WHEN create_role_play_10_time IS NULL THEN 'Create_role_play_10'
        END AS missing_node_id

    FROM node_hit_before_hide
)

SELECT
    "$part_date" AS "激活日期",
    "#distinct_id",
    first_active_time AS "首次激活launch_scene_start时间",
    first_hide_time AS "首次ta_mg_hide时间",
    active_to_hide_cost_seconds AS "首次激活到ta_mg_hide耗时_秒",
    first_hide_duration AS "ta_mg_hide事件耗时",

    loss_type AS "流失判断",
    missing_node_id AS "未触发节点",

    launch_scene_loading_success_time AS "launch_scene_loading_success时间",
    login_nebula_success_first_time AS "login_nebula_success_first时间",
    login_game_success_first_time AS "login_game_success_first时间",
    create_role_play_10_time AS "Create_role_play_10时间"

FROM result
WHERE loss_type IS NOT NULL
  AND ${PartDate:date1}
ORDER BY
    "激活日期",
    missing_node_id,
    active_to_hide_cost_seconds DESC
;