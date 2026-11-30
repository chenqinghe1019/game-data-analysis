SELECT
    dense_rank() OVER (
        ORDER BY q.node_num_sort, q."node_id"
    ) AS "序号",
    q."新增日期",
    q."node_id",
    q."触发设备数",
    q."最终停留设备数",
    q."最终停留且触发跳过剧情设备数",
    q."最终停留且触发战斗设备数",
    q."最终停留且触发跳过剧情设备数" * 1.0000 / NULLIF(q."最终停留设备数", 0) AS "停留设备跳过剧情占比",
    q."最终停留且触发战斗设备数" * 1.0000 / NULLIF(q."最终停留设备数", 0) AS "停留设备触发战斗占比"
FROM
(
    SELECT
        t."新增日期",
        t."node_id",
        t.play_node_num AS node_num_sort,

        count(DISTINCT t."#distinct_id") AS "触发设备数",

        count(
            DISTINCT CASE
                WHEN t.play_node_num = t.final_node_num
                THEN t."#distinct_id"
            END
        ) AS "最终停留设备数",

        count(
            DISTINCT CASE
                WHEN t.play_node_num = t.final_node_num
                 AND t.has_skip = 1
                THEN t."#distinct_id"
            END
        ) AS "最终停留且触发跳过剧情设备数",

        count(
            DISTINCT CASE
                WHEN t.play_node_num = t.final_node_num
                 AND t.has_war_start_first = 1
                THEN t."#distinct_id"
            END
        ) AS "最终停留且触发战斗设备数"

    FROM
    (
        SELECT
            r."#distinct_id",
            r."新增日期",
            r."node_id",
            r.play_node_num,

            max(r.play_node_num) OVER (
                PARTITION BY r."#distinct_id", r."新增日期"
            ) AS final_node_num,

            max(
                CASE
                    WHEN r."node_id" = 'Create_role_play_skip' THEN 1
                    ELSE 0
                END
            ) OVER (
                PARTITION BY r."#distinct_id", r."新增日期"
            ) AS has_skip,

            max(
                CASE
                    WHEN r."node_id" = 'war_start_first' THEN 1
                    ELSE 0
                END
            ) OVER (
                PARTITION BY r."#distinct_id", r."新增日期"
            ) AS has_war_start_first

        FROM
        (
            SELECT
                f."#distinct_id",
                f."新增日期",
                e."node_id",
                try_cast(
                    regexp_extract(e."node_id", '^Create_role_play_([0-9]+)$', 1)
                    AS integer
                ) AS play_node_num
            FROM
            (
                SELECT
                    "#distinct_id",
                    date(min("#event_time")) AS "新增日期"
                FROM v_event_44
                WHERE "$part_event" = 'active_log'
                  AND ${PartDate:date1}
                  AND "#event_time" >= TIMESTAMP '2026-06-01 00:00:00'
                  AND "node_id" = 'launch_scene_start'
                GROUP BY "#distinct_id"
            ) f
            JOIN v_event_44 e
                ON f."#distinct_id" = e."#distinct_id"
               AND e."$part_event" = 'active_log'
               AND date(e."$part_date") BETWEEN f."新增日期"
                                          AND date_add('day', 1, f."新增日期")
               AND (
                    regexp_like(e."node_id", '^Create_role_play_[0-9]+$')
                    OR e."node_id" = 'Create_role_play_skip'
                    OR e."node_id" = 'war_start_first'
               )
        ) r
    ) t
    WHERE t.play_node_num IS NOT NULL
    GROUP BY
        t."新增日期",
        t."node_id",
        t.play_node_num
) q
ORDER BY
    q."新增日期",
    "序号";