SELECT COUNT(*) AS "对比行数",COUNT_IF(a."数据日期" IS NULL OR b."数据日期" IS NULL) AS "行集合差异",COUNT_IF(a."进入次数" IS DISTINCT FROM b."进入次数" OR a."进入人数" IS DISTINCT FROM b."进入人数" OR a."通关次数" IS DISTINCT FROM b."通关次数" OR a."通关人数" IS DISTINCT FROM b."通关人数" OR a."失败次数" IS DISTINCT FROM b."失败次数" OR a."失败人数" IS DISTINCT FROM b."失败人数" OR a."人均失败次数" IS DISTINCT FROM b."人均失败次数" OR a."退出次数" IS DISTINCT FROM b."退出次数" OR a."退出人数" IS DISTINCT FROM b."退出人数" OR a."重玩次数" IS DISTINCT FROM b."重玩次数" OR a."重玩人数" IS DISTINCT FROM b."重玩人数" OR a."通关率" IS DISTINCT FROM b."通关率" OR a."驻留率" IS DISTINCT FROM b."驻留率" OR a."关卡转化率" IS DISTINCT FROM b."关卡转化率" OR a."总转化率" IS DISTINCT FROM b."总转化率") AS "原指标差异行数" FROM (-- 54_6085：保留原关卡指标，补充完整次日回流与本关重进指标。
-- 当前事件一次聚合，同时生成关卡行和全事件活跃人数基数。
SELECT
    a.day AS "数据日期",
    a.battle_type AS "玩法类型",
    a.battle_type_name AS "玩法名称",
    a.map_id AS "关卡名称",
    a.starts AS "进入次数",
    a.entry_users AS "进入人数",
    a.passes AS "通关次数",
    a.pass_users AS "通关人数",
    a.failures AS "失败次数",
    a.fail_users AS "失败人数",
    CAST(ROUND(a.failures * 1.000000000000 / NULLIF(a.fail_users, 0), 2) AS decimal(18,2)) AS "人均失败次数",
    a.exits AS "退出次数",
    a.exit_users AS "退出人数",
    a.replays AS "重玩次数",
    a.replay_users AS "重玩人数",
    CAST(ROUND(a.pass_users * 1.000000000000 / NULLIF(a.entry_users, 0), 4) AS decimal(18,4)) AS "通关率",
    IF(
        a.next_users IS NULL,
        NULL,
        CAST(ROUND((a.entry_users - a.next_users) * 1.000000000000 / NULLIF(a.entry_users, 0), 4) AS decimal(18,4))
    ) AS "驻留率",
    CAST(ROUND(a.entry_users * 1.000000000000 / NULLIF(COALESCE(a.prev_users, a.base_users), 0), 4) AS decimal(18,4)) AS "关卡转化率",
    CAST(ROUND(a.entry_users * 1.000000000000 / NULLIF(a.base_users, 0), 4) AS decimal(18,4)) AS "总转化率",

    -- 次日必须已完整结束；今天、昨天的新增五项均留空。
    IF(DATE_ADD('day', 1, DATE(a.day)) < CURRENT_DATE, a.return_users, NULL) AS "次日回流人数",
    IF(
        DATE_ADD('day', 1, DATE(a.day)) < CURRENT_DATE,
        CAST(ROUND(a.return_users * 1.000000000000 / NULLIF(a.entry_users, 0), 4) AS decimal(18,4)),
        NULL
    ) AS "次日回流率",
    IF(
        DATE_ADD('day', 1, DATE(a.day)) < CURRENT_DATE,
        CAST(ROUND(1 - a.return_users * 1.000000000000 / NULLIF(a.entry_users, 0), 4) AS decimal(18,4)),
        NULL
    ) AS "驻留流失率",
    IF(DATE_ADD('day', 1, DATE(a.day)) < CURRENT_DATE, a.next_level_starts, NULL) AS "次日本关进入次数",
    IF(
        DATE_ADD('day', 1, DATE(a.day)) < CURRENT_DATE,
        CAST(ROUND(a.next_level_starts * 1.000000000000 / NULLIF(a.next_level_users, 0), 2) AS decimal(18,2)),
        NULL
    ) AS "次日人均进入次数"
FROM
(
    -- 原有前后关卡窗口：先保留完整关卡集合，最后再套关卡名称参数。
    SELECT
        k.*,
        LAG(entry_users) OVER (
            PARTITION BY day, channel, battle_type, battle_type_name
            ORDER BY map_id NULLS LAST
        ) AS prev_users,
        LEAD(entry_users) OVER (
            PARTITION BY day, channel, battle_type, battle_type_name
            ORDER BY map_id NULLS LAST
        ) AS next_users
    FROM
    (
        SELECT z.*
        FROM
        (
            -- 基数取同一天所有事件的去重玩家；不把分玩法的人数求和。
            SELECT
                g.*,
                MAX(IF(g.is_base = 1, g.all_users, NULL)) OVER (
                    PARTITION BY g.day, g.channel
                ) AS base_users
            FROM
            (
                SELECT
                    c.day,
                    '全部渠道' AS channel,
                    c.battle_type,
                    c.battle_type_name,
                    c.map_id,
                    IF(GROUPING(c.battle_type, c.battle_type_name, c.map_id) = 7, 1, 0) AS is_base,
                    COUNT(DISTINCT c.pid) AS all_users,
                    SUM(c.battle_events) AS battle_events,
                    SUM(c.starts) AS starts,
                    COUNT(DISTINCT IF(c.starts > 0, c.pid, NULL)) AS entry_users,
                    SUM(c.passes) AS passes,
                    COUNT(DISTINCT IF(c.passes > 0, c.pid, NULL)) AS pass_users,
                    SUM(c.failures) AS failures,
                    COUNT(DISTINCT IF(c.failures > 0, c.pid, NULL)) AS fail_users,
                    SUM(c.exits) AS exits,
                    COUNT(DISTINCT IF(c.exits > 0, c.pid, NULL)) AS exit_users,
                    SUM(c.replays) AS replays,
                    COUNT(DISTINCT IF(c.replays > 0, c.pid, NULL)) AS replay_users,
                    COUNT(DISTINCT IF(c.starts > 0 AND n.pid IS NOT NULL, c.pid, NULL)) AS return_users,
                    SUM(
                        IF(
                            c.starts > 0,
                            COALESCE(ELEMENT_AT(n.level_starts, ROW(c.battle_type, c.battle_type_name, COALESCE(CAST(c.map_id AS varchar), '__NULL_MAP_ID__'))), 0),
                            0
                        )
                    ) AS next_level_starts,
                    COUNT(DISTINCT IF(
                        c.starts > 0
                        AND COALESCE(ELEMENT_AT(n.level_starts, ROW(c.battle_type, c.battle_type_name, COALESCE(CAST(c.map_id AS varchar), '__NULL_MAP_ID__'))), 0) > 0,
                        c.pid,
                        NULL
                    )) AS next_level_users
                FROM
                (
                    -- 第一次聚合仍保留游戏键，避免同一玩家在不同游戏串联。
                    SELECT
                        f.day,
                        f.pid,
                        f.game_name,
                        f.battle_type,
                        f.battle_type_name,
                        f.map_id,
                        COUNT_IF(f.event_name IN ('battle_start', 'battle_result')) AS battle_events,
                        COUNT_IF(f.event_name = 'battle_start') AS starts,
                        COUNT_IF(f.event_name = 'battle_result' AND f.battle_result = 1) AS passes,
                        COUNT_IF(f.event_name = 'battle_result' AND f.battle_result = 2) AS failures,
                        COUNT_IF(f.event_name = 'battle_result' AND f.battle_result = 3) AS exits,
                        COUNT_IF(f.event_name = 'battle_result' AND f.battle_result = 4) AS replays
                    FROM
                    (
                        SELECT *
                        FROM
                        (
                            SELECT
                                e."$part_date" AS day,
                                u.pid,
                                u.reg_day,
                                u.channel_id AS reg_channel,
                                e.game_name,
                                e."$part_event" AS event_name,
                                COALESCE(e.battle_type, '未知模式') AS battle_type,
                                COALESCE(NULLIF(e.battle_type_name, ''), e.battle_type, '未知模式') AS battle_type_name,
                                e.map_id,
                                e.battle_result,
                                e.battle_time,
                                e.remain_screw_num
                            FROM ta.v_event_54 e
                            INNER JOIN
                            (
                                SELECT "#user_id", pid, reg_day, channel_id
                                FROM
                                (
                                    SELECT r.*, CAST(reg_day AS varchar) AS "$part_date"
                                    FROM
                                    (
                                        -- 身份优先级、首登日期和首次渠道窗口与原报表一致。
                                        SELECT
                                            "#user_id",
                                            COALESCE(NULLIF(nb_open_id, ''), NULLIF("#account_id", ''), CAST("#user_id" AS varchar)) AS pid,
                                            DATE(MIN(first_login_time) OVER (
                                                PARTITION BY COALESCE(NULLIF(nb_open_id, ''), NULLIF("#account_id", ''), CAST("#user_id" AS varchar))
                                            )) AS reg_day,
                                            COALESCE(FIRST_VALUE(channel_id) OVER (
                                                PARTITION BY COALESCE(NULLIF(nb_open_id, ''), NULLIF("#account_id", ''), CAST("#user_id" AS varchar))
                                                ORDER BY first_login_time NULLS LAST
                                            ), '未知') AS channel_id
                                        FROM ta.v_user_54
                                    ) r
                                ) registered
                                WHERE ${PartDate:date2}
                                  AND ${Selector:selector3}
                            ) u
                                ON e."#user_id" = u."#user_id"
                            WHERE ${PartDate:date1}
                        ) f
                        WHERE ${Selector:selector4}
                    ) f
                    GROUP BY
                        f.day, f.pid, f.game_name, f.battle_type, f.battle_type_name, f.map_id
                ) c
                LEFT JOIN
                (
                    -- 每个次日、玩家、游戏仅一行：任意关卡回流标记和各本关进入次数字典。
                    SELECT
                        d.event_day,
                        d.pid,
                        d.game_name,
                        MAP_AGG(
                            ROW(d.battle_type, d.battle_type_name, COALESCE(CAST(d.map_id AS varchar), '__NULL_MAP_ID__')),
                            d.starts
                        ) AS level_starts
                    FROM
                    (
                        SELECT
                            shifted.event_day,
                            shifted.pid,
                            shifted.game_name,
                            shifted.battle_type,
                            shifted.battle_type_name,
                            shifted.map_id,
                            COUNT(*) AS starts
                        FROM
                        (
                            -- 将次日分区投影成前一天，让同一统计日期参数覆盖其完整次日。
                            -- 该表达式可能影响原始分区裁剪，需实测查询计划与扫描量。
                            SELECT
                                CAST(DATE_ADD('day', -1, DATE(e."$part_date")) AS varchar) AS "$part_date",
                                DATE(e."$part_date") AS event_day,
                                u.pid,
                                e.game_name,
                                COALESCE(e.battle_type, '未知模式') AS battle_type,
                                COALESCE(NULLIF(e.battle_type_name, ''), e.battle_type, '未知模式') AS battle_type_name,
                                e.map_id
                            FROM ta.v_event_54 e
                            INNER JOIN
                            (
                                -- 次日查全量身份映射，不重复施加注册日期、渠道或新老筛选。
                                SELECT
                                    "#user_id",
                                    COALESCE(NULLIF(nb_open_id, ''), NULLIF("#account_id", ''), CAST("#user_id" AS varchar)) AS pid
                                FROM ta.v_user_54
                            ) u
                                ON e."#user_id" = u."#user_id"
                            WHERE e."$part_event" = 'battle_start'
                        ) shifted
                        WHERE ${PartDate:date1}
                        GROUP BY
                            shifted.event_day, shifted.pid, shifted.game_name,
                            shifted.battle_type, shifted.battle_type_name, shifted.map_id
                    ) d
                    GROUP BY d.event_day, d.pid, d.game_name
                ) n
                    ON n.event_day = DATE_ADD('day', 1, DATE(c.day))
                   AND n.pid = c.pid
                   AND n.game_name IS NOT DISTINCT FROM c.game_name
                GROUP BY GROUPING SETS (
                    (c.day),
                    (c.day, c.battle_type, c.battle_type_name, c.map_id)
                )
            ) g
        ) z
        -- 基数行参与窗口取值后移除；只有非战斗事件的伪关卡行也移除。
        WHERE z.is_base = 0
          AND z.battle_events > 0
    ) k
) a
WHERE ('${Variable5}' = '全部' OR a.map_id = TRY_CAST('${Variable5}' AS double))
) a FULL JOIN (-- 54_6085：驻留用户=当天进入本关且当天未通关；次日五项统一按驻留人群统计。
-- 当前事件一次聚合，同时生成关卡行和全事件活跃人数基数。
SELECT
    a.day AS "数据日期",
    a.battle_type AS "玩法类型",
    a.battle_type_name AS "玩法名称",
    a.map_id AS "关卡名称",
    a.starts AS "进入次数",
    a.entry_users AS "进入人数",
    a.passes AS "通关次数",
    a.pass_users AS "通关人数",
    a.failures AS "失败次数",
    a.fail_users AS "失败人数",
    CAST(ROUND(a.failures * 1.000000000000 / NULLIF(a.fail_users, 0), 2) AS decimal(18,2)) AS "人均失败次数",
    a.exits AS "退出次数",
    a.exit_users AS "退出人数",
    a.replays AS "重玩次数",
    a.replay_users AS "重玩人数",
    CAST(ROUND(a.pass_users * 1.000000000000 / NULLIF(a.entry_users, 0), 4) AS decimal(18,4)) AS "通关率",
    IF(
        a.next_users IS NULL,
        NULL,
        CAST(ROUND((a.entry_users - a.next_users) * 1.000000000000 / NULLIF(a.entry_users, 0), 4) AS decimal(18,4))
    ) AS "驻留率",
    CAST(ROUND(a.entry_users * 1.000000000000 / NULLIF(COALESCE(a.prev_users, a.base_users), 0), 4) AS decimal(18,4)) AS "关卡转化率",
    CAST(ROUND(a.entry_users * 1.000000000000 / NULLIF(a.base_users, 0), 4) AS decimal(18,4)) AS "总转化率",

    -- 次日必须已完整结束；今天、昨天的新增五项均留空。
    IF(DATE_ADD('day', 1, DATE(a.day)) < CURRENT_DATE, a.return_users, NULL) AS "次日回流人数",
    IF(
        DATE_ADD('day', 1, DATE(a.day)) < CURRENT_DATE,
        CAST(ROUND(a.return_users * 1.000000000000 / NULLIF(a.resident_users, 0), 4) AS decimal(18,4)),
        NULL
    ) AS "次日回流率",
    IF(
        DATE_ADD('day', 1, DATE(a.day)) < CURRENT_DATE,
        CAST(ROUND(1 - a.return_users * 1.000000000000 / NULLIF(a.resident_users, 0), 4) AS decimal(18,4)),
        NULL
    ) AS "驻留流失率",
    IF(DATE_ADD('day', 1, DATE(a.day)) < CURRENT_DATE, a.next_level_starts, NULL) AS "次日本关进入次数",
    IF(
        DATE_ADD('day', 1, DATE(a.day)) < CURRENT_DATE,
        CAST(ROUND(a.next_level_starts * 1.000000000000 / NULLIF(a.next_level_users, 0), 2) AS decimal(18,2)),
        NULL
    ) AS "次日人均进入次数"
FROM
(
    -- 原有前后关卡窗口：先保留完整关卡集合，最后再套关卡名称参数。
    SELECT
        k.*,
        LAG(entry_users) OVER (
            PARTITION BY day, channel, battle_type, battle_type_name
            ORDER BY map_id NULLS LAST
        ) AS prev_users,
        LEAD(entry_users) OVER (
            PARTITION BY day, channel, battle_type, battle_type_name
            ORDER BY map_id NULLS LAST
        ) AS next_users
    FROM
    (
        SELECT z.*
        FROM
        (
            -- 基数取同一天所有事件的去重玩家；不把分玩法的人数求和。
            SELECT
                g.*,
                MAX(IF(g.is_base = 1, g.all_users, NULL)) OVER (
                    PARTITION BY g.day, g.channel
                ) AS base_users
            FROM
            (
                SELECT
                    c.day,
                    '全部渠道' AS channel,
                    c.battle_type,
                    c.battle_type_name,
                    c.map_id,
                    IF(GROUPING(c.battle_type, c.battle_type_name, c.map_id) = 7, 1, 0) AS is_base,
                    COUNT(DISTINCT c.pid) AS all_users,
                    SUM(c.battle_events) AS battle_events,
                    SUM(c.starts) AS starts,
                    COUNT(DISTINCT IF(c.starts > 0, c.pid, NULL)) AS entry_users,
                    SUM(c.passes) AS passes,
                    COUNT(DISTINCT IF(c.passes > 0, c.pid, NULL)) AS pass_users,
                    SUM(c.failures) AS failures,
                    COUNT(DISTINCT IF(c.failures > 0, c.pid, NULL)) AS fail_users,
                    SUM(c.exits) AS exits,
                    COUNT(DISTINCT IF(c.exits > 0, c.pid, NULL)) AS exit_users,
                    SUM(c.replays) AS replays,
                    COUNT(DISTINCT IF(c.replays > 0, c.pid, NULL)) AS replay_users,
                    -- 驻留必须按玩家逐个判断，不能用进入人数减通关人数代替。
                    COUNT(DISTINCT IF(c.starts > 0 AND c.passes = 0, c.pid, NULL)) AS resident_users,
                    COUNT(DISTINCT IF(c.starts > 0 AND c.passes = 0 AND n.pid IS NOT NULL, c.pid, NULL)) AS return_users,
                    SUM(
                        IF(
                            c.starts > 0 AND c.passes = 0,
                            COALESCE(ELEMENT_AT(n.level_starts, ROW(c.battle_type, c.battle_type_name, COALESCE(CAST(c.map_id AS varchar), '__NULL_MAP_ID__'))), 0),
                            0
                        )
                    ) AS next_level_starts,
                    COUNT(DISTINCT IF(
                        c.starts > 0 AND c.passes = 0
                        AND COALESCE(ELEMENT_AT(n.level_starts, ROW(c.battle_type, c.battle_type_name, COALESCE(CAST(c.map_id AS varchar), '__NULL_MAP_ID__'))), 0) > 0,
                        c.pid,
                        NULL
                    )) AS next_level_users
                FROM
                (
                    -- 第一次聚合仍保留游戏键，避免同一玩家在不同游戏串联。
                    SELECT
                        f.day,
                        f.pid,
                        f.game_name,
                        f.battle_type,
                        f.battle_type_name,
                        f.map_id,
                        COUNT_IF(f.event_name IN ('battle_start', 'battle_result')) AS battle_events,
                        COUNT_IF(f.event_name = 'battle_start') AS starts,
                        COUNT_IF(f.event_name = 'battle_result' AND f.battle_result = 1) AS passes,
                        COUNT_IF(f.event_name = 'battle_result' AND f.battle_result = 2) AS failures,
                        COUNT_IF(f.event_name = 'battle_result' AND f.battle_result = 3) AS exits,
                        COUNT_IF(f.event_name = 'battle_result' AND f.battle_result = 4) AS replays
                    FROM
                    (
                        SELECT *
                        FROM
                        (
                            SELECT
                                e."$part_date" AS day,
                                u.pid,
                                u.reg_day,
                                u.channel_id AS reg_channel,
                                e.game_name,
                                e."$part_event" AS event_name,
                                COALESCE(e.battle_type, '未知模式') AS battle_type,
                                COALESCE(NULLIF(e.battle_type_name, ''), e.battle_type, '未知模式') AS battle_type_name,
                                e.map_id,
                                e.battle_result,
                                e.battle_time,
                                e.remain_screw_num
                            FROM ta.v_event_54 e
                            INNER JOIN
                            (
                                SELECT "#user_id", pid, reg_day, channel_id
                                FROM
                                (
                                    SELECT r.*, CAST(reg_day AS varchar) AS "$part_date"
                                    FROM
                                    (
                                        -- 身份优先级、首登日期和首次渠道窗口与原报表一致。
                                        SELECT
                                            "#user_id",
                                            COALESCE(NULLIF(nb_open_id, ''), NULLIF("#account_id", ''), CAST("#user_id" AS varchar)) AS pid,
                                            DATE(MIN(first_login_time) OVER (
                                                PARTITION BY COALESCE(NULLIF(nb_open_id, ''), NULLIF("#account_id", ''), CAST("#user_id" AS varchar))
                                            )) AS reg_day,
                                            COALESCE(FIRST_VALUE(channel_id) OVER (
                                                PARTITION BY COALESCE(NULLIF(nb_open_id, ''), NULLIF("#account_id", ''), CAST("#user_id" AS varchar))
                                                ORDER BY first_login_time NULLS LAST
                                            ), '未知') AS channel_id
                                        FROM ta.v_user_54
                                    ) r
                                ) registered
                                WHERE ${PartDate:date2}
                                  AND ${Selector:selector3}
                            ) u
                                ON e."#user_id" = u."#user_id"
                            WHERE ${PartDate:date1}
                        ) f
                        WHERE ${Selector:selector4}
                    ) f
                    GROUP BY
                        f.day, f.pid, f.game_name, f.battle_type, f.battle_type_name, f.map_id
                ) c
                LEFT JOIN
                (
                    -- 每个次日、玩家、游戏仅一行：任意关卡回流标记和各本关进入次数字典。
                    SELECT
                        d.event_day,
                        d.pid,
                        d.game_name,
                        MAP_AGG(
                            ROW(d.battle_type, d.battle_type_name, COALESCE(CAST(d.map_id AS varchar), '__NULL_MAP_ID__')),
                            d.starts
                        ) AS level_starts
                    FROM
                    (
                        SELECT
                            shifted.event_day,
                            shifted.pid,
                            shifted.game_name,
                            shifted.battle_type,
                            shifted.battle_type_name,
                            shifted.map_id,
                            COUNT(*) AS starts
                        FROM
                        (
                            -- 将次日分区投影成前一天，让同一统计日期参数覆盖其完整次日。
                            -- 该表达式可能影响原始分区裁剪，需实测查询计划与扫描量。
                            SELECT
                                CAST(DATE_ADD('day', -1, DATE(e."$part_date")) AS varchar) AS "$part_date",
                                DATE(e."$part_date") AS event_day,
                                u.pid,
                                e.game_name,
                                COALESCE(e.battle_type, '未知模式') AS battle_type,
                                COALESCE(NULLIF(e.battle_type_name, ''), e.battle_type, '未知模式') AS battle_type_name,
                                e.map_id
                            FROM ta.v_event_54 e
                            INNER JOIN
                            (
                                -- 次日查全量身份映射，不重复施加注册日期、渠道或新老筛选。
                                SELECT
                                    "#user_id",
                                    COALESCE(NULLIF(nb_open_id, ''), NULLIF("#account_id", ''), CAST("#user_id" AS varchar)) AS pid
                                FROM ta.v_user_54
                            ) u
                                ON e."#user_id" = u."#user_id"
                            WHERE e."$part_event" = 'battle_start'
                        ) shifted
                        WHERE ${PartDate:date1}
                        GROUP BY
                            shifted.event_day, shifted.pid, shifted.game_name,
                            shifted.battle_type, shifted.battle_type_name, shifted.map_id
                    ) d
                    GROUP BY d.event_day, d.pid, d.game_name
                ) n
                    ON n.event_day = DATE_ADD('day', 1, DATE(c.day))
                   AND n.pid = c.pid
                   AND n.game_name IS NOT DISTINCT FROM c.game_name
                GROUP BY GROUPING SETS (
                    (c.day),
                    (c.day, c.battle_type, c.battle_type_name, c.map_id)
                )
            ) g
        ) z
        -- 基数行参与窗口取值后移除；只有非战斗事件的伪关卡行也移除。
        WHERE z.is_base = 0
          AND z.battle_events > 0
    ) k
) a
WHERE ('${Variable5}' = '全部' OR a.map_id = TRY_CAST('${Variable5}' AS double))
) b ON a."数据日期" IS NOT DISTINCT FROM b."数据日期" AND a."玩法类型" IS NOT DISTINCT FROM b."玩法类型" AND a."玩法名称" IS NOT DISTINCT FROM b."玩法名称" AND a."关卡名称" IS NOT DISTINCT FROM b."关卡名称"