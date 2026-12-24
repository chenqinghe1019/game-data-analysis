-- 下方了（项目 41）单玩家分天最终阵容
-- 所属空间：游戏行为（参考看板 41_1968_0）
-- 目标看板：单玩家付费路径与分天最终阵容
-- 动态参数：
--   1. ${PartDate:date}  分区日期范围（建议默认近 90 天）
--   2. ${account_id}    单玩家 #account_id（可变内容/Variable 参数，默认测试值 NYCLIOPT99DZ）

SELECT
    hero_lineup."角色ID",
    hero_lineup."创角日期",
    hero_lineup."日期",
    hero_lineup."新增后第N天",
    hero_lineup."当日末次战斗时间",
    hero_lineup."当日末次主线关卡",
    count(*) AS "上阵英雄数",
    array_join(
        array_agg(
            CASE
                WHEN hero_lineup."roleid" = 5031
                    THEN '醒狮萱萱'
                WHEN hero_lineup."roleid" = 4031
                    THEN '雅典娜'
                ELSE coalesce(
                    nullif(trim(hero."heroname"), ''),
                    cast(hero_lineup."roleid" AS varchar)
                )
            END
            || '('
            || coalesce(cast(try_cast(hero_lineup."battle_star" AS bigint) AS varchar), '未获取')
            || '星)'
            ORDER BY hero_lineup."roleid"
        ),
        ','
    ) AS "最终主线阵容_含星级",
    array_join(
        array_agg(
            CASE
                WHEN hero_lineup."roleid" = 5031
                    THEN '醒狮萱萱'
                WHEN hero_lineup."roleid" = 4031
                    THEN '雅典娜'
                ELSE coalesce(
                    nullif(trim(hero."heroname"), ''),
                    cast(hero_lineup."roleid" AS varchar)
                )
            END
            ORDER BY hero_lineup."roleid"
        ),
        ','
    ) AS "最终主线阵容",
    round(avg(hero_lineup."battle_star"), 2) AS "阵容平均星级"
FROM
(
    SELECT
        final_battle."角色ID",
        final_battle."创角日期",
        final_battle."日期",
        final_battle."新增后第N天",
        final_battle."当日末次战斗时间",
        final_battle."当日末次主线关卡",
        t."roleid",
        max(t."battle_star") AS "battle_star"
    FROM
    (
        SELECT
            battle."角色ID",
            battle."创角日期",
            battle."日期",
            battle."新增后第N天",
            max(battle."#event_time") AS "当日末次战斗时间",
            max_by(
                battle."map_id",
                row(
                    battle."#event_time",
                    coalesce(cast(battle."battle_uid" AS varchar), '')
                )
            ) AS "当日末次主线关卡",
            max_by(
                battle."battle_array",
                row(
                    battle."#event_time",
                    coalesce(cast(battle."battle_uid" AS varchar), '')
                )
            ) AS "最终主线阵容数组"
        FROM
        (
            SELECT
                cast(e."#account_id" AS varchar) AS "角色ID",
                date(u."create_role_time") AS "创角日期",
                date(e."#event_time") AS "日期",
                CASE
                    WHEN u."create_role_time" IS NOT NULL
                        THEN date_diff('day', date(u."create_role_time"), date(e."#event_time")) + 1
                    ELSE NULL
                END AS "新增后第N天",
                e."#event_time",
                e."battle_uid",
                e."map_id",
                e."battle_array"
            FROM ta.v_event_41 e
            LEFT JOIN
            (
                SELECT
                    cast(u0."#account_id" AS varchar) AS "account_id",
                    min(u0."create_role_time") AS "create_role_time"
                FROM ta.v_user_41 u0
                WHERE u0."domain" = 'release'
                  AND u0."#account_id" IS NOT NULL
                GROUP BY cast(u0."#account_id" AS varchar)
            ) u
                ON cast(e."#account_id" AS varchar) = u."account_id"
            WHERE ${PartDate:date}
              AND e."$part_event" = 'battle_star'
              AND e."domain" = 'release'
              AND try_cast(e."battle_type" AS bigint) = 1
              AND e."battle_array" IS NOT NULL
              AND cast(e."#account_id" AS varchar) = trim('${account_id}')
        ) battle
        GROUP BY
            battle."角色ID",
            battle."创角日期",
            battle."日期",
            battle."新增后第N天"
    ) final_battle
    CROSS JOIN UNNEST(
        transform(
            final_battle."最终主线阵容数组",
            x -> cast(
                row(
                    try_cast(x.roleid AS bigint),
                    try_cast(x.star AS double)
                )
                AS row(
                    roleid bigint,
                    battle_star double
                )
            )
        )
    ) AS t(
        "roleid",
        "battle_star"
    )
    WHERE t."roleid" IS NOT NULL
    GROUP BY
        final_battle."角色ID",
        final_battle."创角日期",
        final_battle."日期",
        final_battle."新增后第N天",
        final_battle."当日末次战斗时间",
        final_battle."当日末次主线关卡",
        t."roleid"
) hero_lineup
LEFT JOIN
(
    SELECT
        try_cast("heroid" AS bigint) AS "heroid",
        max(cast("heroname" AS varchar)) AS "heroname"
    FROM ta_ext.heroid_41
    WHERE "heroid" IS NOT NULL
    GROUP BY try_cast("heroid" AS bigint)
) hero
    ON hero_lineup."roleid" = hero."heroid"
GROUP BY
    hero_lineup."角色ID",
    hero_lineup."创角日期",
    hero_lineup."日期",
    hero_lineup."新增后第N天",
    hero_lineup."当日末次战斗时间",
    hero_lineup."当日末次主线关卡"
ORDER BY
    hero_lineup."日期" ASC
