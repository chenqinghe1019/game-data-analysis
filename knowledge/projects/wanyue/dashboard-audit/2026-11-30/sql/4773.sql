WITH first_login_success AS (
    SELECT
        "#distinct_id",
        min("#event_time") AS first_login_success_time
    FROM ta.v_event_44
    WHERE "$part_event" = 'active_log'
      AND ${PartDate:date1}
      AND node_id = 'login_game_success_first'
    GROUP BY
        "#distinct_id"
),

last_launch_before_login AS (
    SELECT
        l."#distinct_id",
        max(a."#event_time") AS last_launch_scene_start_time,
        l.first_login_success_time
    FROM first_login_success l
    JOIN ta.v_event_44 a
        ON l."#distinct_id" = a."#distinct_id"
       AND a."#event_time" < l.first_login_success_time
    WHERE a."$part_event" = 'active_log'
      AND ${PartDate:date1}
      AND a.node_id = 'launch_scene_start'
    GROUP BY
        l."#distinct_id",
        l.first_login_success_time
)

SELECT
    "#distinct_id",
    last_launch_scene_start_time AS "前一次launch_scene_start时间",
    first_login_success_time AS "首次login_game_success_first时间",
    date_diff(
        'second',
        last_launch_scene_start_time,
        first_login_success_time
    ) AS "耗时_秒"
FROM last_launch_before_login
ORDER BY
    "耗时_秒" DESC
;