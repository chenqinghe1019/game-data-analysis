WITH first_login AS (
    SELECT
        "#distinct_id",
        min("#event_time") AS first_login_time
    FROM ta.v_event_41
    WHERE "$part_event" = 'active_log'
      AND ${PartDate:date1}
      AND try_cast(node_id AS bigint) = 50
    GROUP BY
        "#distinct_id"
),

last_launch_before_login AS (
    SELECT
        l."#distinct_id",
        max(a."#event_time") AS last_launch_time,
        l.first_login_time
    FROM first_login l
    JOIN ta.v_event_41 a
        ON l."#distinct_id" = a."#distinct_id"
       AND a."#event_time" < l.first_login_time
    WHERE a."$part_event" = 'active_log'
      AND ${PartDate:date1}
      AND try_cast(a.node_id AS bigint) = 10
    GROUP BY
        l."#distinct_id",
        l.first_login_time
)

SELECT
    "#distinct_id",
    last_launch_time AS "前一次Launch时间",
    first_login_time AS "首次Login时间",
    date_diff('second', last_launch_time, first_login_time) AS "耗时_秒",
    round(
        date_diff('second', last_launch_time, first_login_time) / 60.0,
        2
    ) AS "耗时_分钟"
FROM last_launch_before_login
ORDER BY
    "耗时_秒" DESC
;