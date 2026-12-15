-- 下方了（v41）：微信小游戏 × ad_platform 有值人群，以“新增后30日内流失用户”为总群体，观察 nb_open_id 维度 30~59 日 / 60 日以上回流（按首次登录自然周统计）
-- 表：ta.v_user_41 / ta.v_event_41 / ta_ext.channel_id_41
-- 核心口径（2026-12-15 用户确认版）：
-- 1. 正式环境 domain = 'release'；主体为非空 nb_open_id；活跃事件为 in_out_log（截至昨日）。
-- 2. 来源渠道 active_channel 与媒体 ad_platform 取同一 nb_open_id 最早角色（按 create_role_time，空值依次回退 #reg_time / #active_time）：
--    - 渠道关联去重后的 ta_ext.channel_id_41，筛选 channel_name = '微信小游戏'（3056211）。
--    - ad_platform 非空且非空字符串，排除 natural / 自然量。
-- 3. 目标群体（分母）= 新增后 30 日内（D1~D30，即 login_date <= first_login_date + 29 天）流失的 nb_open_id，按 3 类互斥状态严格加总（剔除 8~29 天短期断登误算）：
--    - 30至59日回流：在新增 D1~D30 内最后一次登录后，间隔 30~59 天再次登录；
--    - 60日以上回流：在新增 D1~D30 内最后一次登录后，间隔 >= 60 天再次登录；
--    - 流失后再没登录：未发生上述 D1~D30 内 >= 30 天断登回流，且全局最后一次登录落在 D1~D30 内并连续满 7 天（last_login_date + 7 <= 昨日）再未登录过；
--    - 新增30日内流失人数 = 流失后再没登录人数 + 30至59日回流人数 + 60日以上回流人数。
--    （注：新增 D1~D30 内未发生 >= 30 天断登、且 D30 之后仍有登录的玩家不计入本群体。）
-- 4. 回流占比分母统一为“新增30日内流失人数”，输出 0~1 四位小数。
-- 5. 整周成熟保护（week_end = week_start + 6，其 D30 = week_start + 35）：
--    - 新增30日内流失成熟：week_start + 42（D30 + 7天流失确认）<= 昨日，未满则流失与回流列输出 NULL；
--    - 30至59日回流占比完全成熟：week_start + 94（D30 + 59天）<= 昨日，未满则占比输出 NULL；
--    - 60日以上回流占比 / 总回流占比：week_start + 95（D30 + 60天）<= 昨日，未满则占比输出 NULL（已满 30 日流失的周仍展示已观察到的回流人数便于核对加总）。
-- 6. ${PartDate:date} 筛选 nb_open_id 的全局首次登录日期，不截断历史首登与后续回流观察窗；建议按完整周一至周日选择。

SELECT
    date_trunc('week', p.first_login_date) AS "首次登录周起始日",
    concat(
        cast(date_trunc('week', p.first_login_date) AS varchar),
        ' ~ ',
        cast(date_add('day', 6, date_trunc('week', p.first_login_date)) AS varchar)
    ) AS "首次登录周",

    CASE
        WHEN date_add('day', 95, date_trunc('week', p.first_login_date)) <= date_add('day', -1, current_date)
        THEN '30-59日已完全成熟/60日+持续累计'
        WHEN date_add('day', 94, date_trunc('week', p.first_login_date)) <= date_add('day', -1, current_date)
        THEN '30-59日已完全成熟/60日+未满'
        WHEN date_add('day', 42, date_trunc('week', p.first_login_date)) <= date_add('day', -1, current_date)
        THEN '新增30日流失已成熟/回流观察中'
        ELSE '新增30日流失未成熟'
    END AS "观察成熟状态",

    count(DISTINCT p.nb_open_id) AS "首次登录人数",

    CASE
        WHEN date_add('day', 42, date_trunc('week', p.first_login_date)) <= date_add('day', -1, current_date)
        THEN count(
            DISTINCT CASE
                WHEN p.churn_type IN ('churn_no_return', 'return_30_59', 'return_60_plus')
                THEN p.nb_open_id
            END
        )
        ELSE NULL
    END AS "新增30日内流失人数",

    CASE
        WHEN date_add('day', 42, date_trunc('week', p.first_login_date)) <= date_add('day', -1, current_date)
        THEN count(
            DISTINCT CASE
                WHEN p.churn_type = 'churn_no_return'
                THEN p.nb_open_id
            END
        )
        ELSE NULL
    END AS "流失后再没登录人数",

    CASE
        WHEN date_add('day', 42, date_trunc('week', p.first_login_date)) <= date_add('day', -1, current_date)
        THEN count(
            DISTINCT CASE
                WHEN p.churn_type = 'return_30_59'
                THEN p.nb_open_id
            END
        )
        ELSE NULL
    END AS "30至59日回流人数",

    CASE
        WHEN date_add('day', 42, date_trunc('week', p.first_login_date)) <= date_add('day', -1, current_date)
        THEN count(
            DISTINCT CASE
                WHEN p.churn_type = 'return_60_plus'
                THEN p.nb_open_id
            END
        )
        ELSE NULL
    END AS "60日以上回流人数",

    CASE
        WHEN date_add('day', 42, date_trunc('week', p.first_login_date)) <= date_add('day', -1, current_date)
        THEN count(
            DISTINCT CASE
                WHEN p.churn_type IN ('return_30_59', 'return_60_plus')
                THEN p.nb_open_id
            END
        )
        ELSE NULL
    END AS "30日及以上回流总人数",

    CASE
        WHEN date_add('day', 42, date_trunc('week', p.first_login_date)) <= date_add('day', -1, current_date)
        THEN round(
            count(
                DISTINCT CASE
                    WHEN p.churn_type IN ('churn_no_return', 'return_30_59', 'return_60_plus')
                    THEN p.nb_open_id
                END
            ) * 1.0000
            / nullif(count(DISTINCT p.nb_open_id), 0),
            4
        )
        ELSE NULL
    END AS "新增30日内流失占比",

    CASE
        WHEN date_add('day', 94, date_trunc('week', p.first_login_date)) <= date_add('day', -1, current_date)
        THEN round(
            count(
                DISTINCT CASE
                    WHEN p.churn_type = 'return_30_59'
                    THEN p.nb_open_id
                END
            ) * 1.0000
            / nullif(
                count(
                    DISTINCT CASE
                        WHEN p.churn_type IN ('churn_no_return', 'return_30_59', 'return_60_plus')
                        THEN p.nb_open_id
                    END
                ),
                0
            ),
            4
        )
        ELSE NULL
    END AS "30至59日回流占比",

    CASE
        WHEN date_add('day', 95, date_trunc('week', p.first_login_date)) <= date_add('day', -1, current_date)
        THEN round(
            count(
                DISTINCT CASE
                    WHEN p.churn_type = 'return_60_plus'
                    THEN p.nb_open_id
                END
            ) * 1.0000
            / nullif(
                count(
                    DISTINCT CASE
                        WHEN p.churn_type IN ('churn_no_return', 'return_30_59', 'return_60_plus')
                        THEN p.nb_open_id
                    END
                ),
                0
            ),
            4
        )
        ELSE NULL
    END AS "60日以上回流占比",

    CASE
        WHEN date_add('day', 95, date_trunc('week', p.first_login_date)) <= date_add('day', -1, current_date)
        THEN round(
            count(
                DISTINCT CASE
                    WHEN p.churn_type IN ('return_30_59', 'return_60_plus')
                    THEN p.nb_open_id
                END
            ) * 1.0000
            / nullif(
                count(
                    DISTINCT CASE
                        WHEN p.churn_type IN ('churn_no_return', 'return_30_59', 'return_60_plus')
                        THEN p.nb_open_id
                    END
                ),
                0
            ),
            4
        )
        ELSE NULL
    END AS "30日及以上回流总占比"

FROM (
    SELECT
        base.nb_open_id,
        base.first_login_date,
        base."$part_date",
        CASE
            WHEN base.d30_churn_date IS NOT NULL
             AND date_diff('day', base.d30_churn_date, base.d30_return_date) BETWEEN 30 AND 59
            THEN 'return_30_59'
            WHEN base.d30_churn_date IS NOT NULL
             AND date_diff('day', base.d30_churn_date, base.d30_return_date) >= 60
            THEN 'return_60_plus'
            WHEN base.d30_churn_date IS NULL
             AND base.last_login_date <= date_add('day', 29, base.first_login_date)
             AND date_add('day', 7, base.last_login_date) <= date_add('day', -1, current_date)
            THEN 'churn_no_return'
            ELSE 'not_churn_in_d30'
        END AS churn_type
    FROM (
        SELECT
            seq.nb_open_id,
            seq.first_login_date,
            max(seq.login_date) AS last_login_date,
            cast(seq.first_login_date AS varchar) AS "$part_date",
            min(
                CASE
                    WHEN seq.login_date <= date_add('day', 29, seq.first_login_date)
                     AND seq.next_login_date IS NOT NULL
                     AND date_diff('day', seq.login_date, seq.next_login_date) >= 30
                    THEN seq.login_date
                END
            ) AS d30_churn_date,
            min(
                CASE
                    WHEN seq.login_date <= date_add('day', 29, seq.first_login_date)
                     AND seq.next_login_date IS NOT NULL
                     AND date_diff('day', seq.login_date, seq.next_login_date) >= 30
                    THEN seq.next_login_date
                END
            ) AS d30_return_date
        FROM (
            SELECT
                d.nb_open_id,
                d.login_date,
                min(d.login_date) OVER (PARTITION BY d.nb_open_id) AS first_login_date,
                lead(d.login_date) OVER (
                    PARTITION BY d.nb_open_id
                    ORDER BY d.login_date ASC
                ) AS next_login_date
            FROM (
                SELECT
                    acc.nb_open_id,
                    ev.login_date
                FROM (
                    SELECT
                        "#account_id",
                        date("$part_date") AS login_date
                    FROM ta.v_event_41
                    WHERE "$part_event" = 'in_out_log'
                      AND "domain" = 'release'
                      AND "$part_date" >= '2025-01-01'
                      AND "$part_date" <= cast(date_add('day', -1, current_date) AS varchar)
                      AND "#account_id" IS NOT NULL
                    GROUP BY "#account_id", date("$part_date")
                ) ev
                INNER JOIN (
                    SELECT
                        u."#account_id",
                        u.nb_open_id
                    FROM (
                        SELECT
                            "#account_id",
                            "nb_open_id" AS nb_open_id,
                            first_value(regexp_replace(trim(cast("channel_id" AS varchar)), '\.0$', '')) OVER (
                                PARTITION BY "nb_open_id"
                                ORDER BY
                                    coalesce("create_role_time", "#reg_time", "#active_time", timestamp '2099-12-31 00:00:00') ASC,
                                    "#account_id" ASC
                            ) AS active_channel,
                            first_value(nullif(trim(cast("ad_platform" AS varchar)), '')) OVER (
                                PARTITION BY "nb_open_id"
                                ORDER BY
                                    coalesce("create_role_time", "#reg_time", "#active_time", timestamp '2099-12-31 00:00:00') ASC,
                                    "#account_id" ASC
                            ) AS ad_platform
                        FROM ta.v_user_41
                        WHERE "domain" = 'release'
                          AND "nb_open_id" IS NOT NULL
                          AND trim(cast("nb_open_id" AS varchar)) <> ''
                          AND "#account_id" IS NOT NULL
                    ) u
                    INNER JOIN (
                        SELECT
                            regexp_replace(trim(cast("channel_id" AS varchar)), '\.0$', '') AS channel_id,
                            max("channel_name") AS channel_name
                        FROM ta_ext.channel_id_41
                        GROUP BY regexp_replace(trim(cast("channel_id" AS varchar)), '\.0$', '')
                    ) ch
                        ON u.active_channel = ch.channel_id
                    WHERE ch.channel_name = '微信小游戏'
                      AND u.ad_platform IS NOT NULL
                      AND lower(u.ad_platform) NOT IN ('natural', '自然量')
                    GROUP BY u."#account_id", u.nb_open_id
                ) acc
                    ON ev."#account_id" = acc."#account_id"
                GROUP BY acc.nb_open_id, ev.login_date
            ) d
        ) seq
        GROUP BY seq.nb_open_id, seq.first_login_date
    ) base
) p
WHERE ${PartDate:date}
GROUP BY date_trunc('week', p.first_login_date)
ORDER BY date_trunc('week', p.first_login_date) ASC
