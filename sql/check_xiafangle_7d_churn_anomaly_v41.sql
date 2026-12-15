-- 下方了（v41）：7日流失异常核查 SQL（对照不同流失口径与事件覆盖差异）
-- 目的：快速定位 7 日流失比例异常的原因：
--   1. 口径差异：终生任意时刻 7 日流失 vs 首登当日后即连续 7 天未登录 vs 首登前 7 天内触发 7 日流失；
--   2. 事件覆盖差异：in_out_log(domain='release') vs in_out_log(不限事件domain) vs 三事件并集(ta_mg_show/active_log/in_out_log)；
--   3. 数据质量核查：是否存在 domain 为空的 in_out_log 导致假断层，以及 nb_open_id 是否存在异常聚合并人。

SELECT
    date_trunc('week', base.first_login_date) AS "首次登录周起始日",
    concat(
        cast(date_trunc('week', base.first_login_date) AS varchar),
        ' ~ ',
        cast(date_add('day', 6, date_trunc('week', base.first_login_date)) AS varchar)
    ) AS "首次登录周",

    count(DISTINCT base.nb_open_id) AS "首次登录人数",

    -- 1. 原SQL口径：in_out_log + domain='release'，终生任意时刻首次连续7日未登录
    count(DISTINCT CASE WHEN base.churn_rel_last_date IS NOT NULL THEN base.nb_open_id END) AS "原口径_终生7日流失人数",
    round(
        count(DISTINCT CASE WHEN base.churn_rel_last_date IS NOT NULL THEN base.nb_open_id END) * 1.0000
        / nullif(count(DISTINCT base.nb_open_id), 0),
        4
    ) AS "原口径_终生7日流失占比",

    -- 2. 去掉事件表 domain='release' 限制后的终生7日流失（核查是否因事件domain空值制造假断层）
    count(DISTINCT CASE WHEN base.churn_inout_all_last_date IS NOT NULL THEN base.nb_open_id END) AS "不限事件domain_终生7日流失人数",
    round(
        count(DISTINCT CASE WHEN base.churn_inout_all_last_date IS NOT NULL THEN base.nb_open_id END) * 1.0000
        / nullif(count(DISTINCT base.nb_open_id), 0),
        4
    ) AS "不限事件domain_终生7日流失占比",

    -- 3. 三事件并集（同3914大盘）后的终生7日流失（核查是否因漏报in_out_log制造假断层）
    count(DISTINCT CASE WHEN base.churn_any3_last_date IS NOT NULL THEN base.nb_open_id END) AS "三事件并集_终生7日流失人数",
    round(
        count(DISTINCT CASE WHEN base.churn_any3_last_date IS NOT NULL THEN base.nb_open_id END) * 1.0000
        / nullif(count(DISTINCT base.nb_open_id), 0),
        4
    ) AS "三事件并集_终生7日流失占比",

    -- 4. 口径对照A：首登当日后连续7天未登录（仅D1活跃，D2~D8均未登录）
    count(
        DISTINCT CASE
            WHEN base.churn_rel_last_date = base.first_login_date
            THEN base.nb_open_id
        END
    ) AS "首登后即连续7天未登录人数",
    round(
        count(
            DISTINCT CASE
                WHEN base.churn_rel_last_date = base.first_login_date
                THEN base.nb_open_id
            END
        ) * 1.0000
        / nullif(count(DISTINCT base.nb_open_id), 0),
        4
    ) AS "首登后即连续7天未登录占比",

    -- 5. 口径对照B：首登前7天内（D1~D7）触发连续7天未登录
    count(
        DISTINCT CASE
            WHEN base.churn_rel_last_date IS NOT NULL
             AND base.churn_rel_last_date <= date_add('day', 6, base.first_login_date)
            THEN base.nb_open_id
        END
    ) AS "首登7日内触发7日流失人数",
    round(
        count(
            DISTINCT CASE
                WHEN base.churn_rel_last_date IS NOT NULL
                 AND base.churn_rel_last_date <= date_add('day', 6, base.first_login_date)
                THEN base.nb_open_id
            END
        ) * 1.0000
        / nullif(count(DISTINCT base.nb_open_id), 0),
        4
    ) AS "首登7日内触发7日流失占比",

    -- 6. 数据质量探针：存在 domain IS NULL 的 in_out_log 人数
    count(DISTINCT CASE WHEN base.has_null_domain_inout = 1 THEN base.nb_open_id END) AS "含domain为空in_out_log人数"

FROM (
    SELECT
        seq.nb_open_id,
        min(CASE WHEN seq.has_inout_rel = 1 THEN seq.login_date END) AS first_login_date,
        cast(min(CASE WHEN seq.has_inout_rel = 1 THEN seq.login_date END) AS varchar) AS "$part_date",
        max(seq.has_inout_null_domain) AS has_null_domain_inout,

        min(
            CASE
                WHEN seq.has_inout_rel = 1
                 AND (
                    (
                        seq.next_date_inout_rel IS NOT NULL
                        AND date_diff('day', seq.login_date, seq.next_date_inout_rel) >= 8
                    )
                    OR (
                        seq.next_date_inout_rel IS NULL
                        AND date_add('day', 7, seq.login_date) <= date_add('day', -1, current_date)
                    )
                 )
                THEN seq.login_date
            END
        ) AS churn_rel_last_date,

        min(
            CASE
                WHEN seq.has_inout_all = 1
                 AND (
                    (
                        seq.next_date_inout_all IS NOT NULL
                        AND date_diff('day', seq.login_date, seq.next_date_inout_all) >= 8
                    )
                    OR (
                        seq.next_date_inout_all IS NULL
                        AND date_add('day', 7, seq.login_date) <= date_add('day', -1, current_date)
                    )
                 )
                THEN seq.login_date
            END
        ) AS churn_inout_all_last_date,

        min(
            CASE
                WHEN (
                    seq.next_date_any3 IS NOT NULL
                    AND date_diff('day', seq.login_date, seq.next_date_any3) >= 8
                )
                OR (
                    seq.next_date_any3 IS NULL
                    AND date_add('day', 7, seq.login_date) <= date_add('day', -1, current_date)
                )
                THEN seq.login_date
            END
        ) AS churn_any3_last_date

    FROM (
        SELECT
            d.nb_open_id,
            d.login_date,
            d.has_inout_rel,
            d.has_inout_all,
            d.has_inout_null_domain,
            min(CASE WHEN d.has_inout_rel = 1 THEN d.login_date END) OVER (
                PARTITION BY d.nb_open_id
                ORDER BY d.login_date ASC
                ROWS BETWEEN 1 FOLLOWING AND UNBOUNDED FOLLOWING
            ) AS next_date_inout_rel,
            min(CASE WHEN d.has_inout_all = 1 THEN d.login_date END) OVER (
                PARTITION BY d.nb_open_id
                ORDER BY d.login_date ASC
                ROWS BETWEEN 1 FOLLOWING AND UNBOUNDED FOLLOWING
            ) AS next_date_inout_all,
            lead(d.login_date) OVER (
                PARTITION BY d.nb_open_id
                ORDER BY d.login_date ASC
            ) AS next_date_any3
        FROM (
            SELECT
                acc.nb_open_id,
                ev.login_date,
                max(ev.has_inout_rel) AS has_inout_rel,
                max(ev.has_inout_all) AS has_inout_all,
                max(ev.has_inout_null_domain) AS has_inout_null_domain
            FROM (
                SELECT
                    "#account_id",
                    date("$part_date") AS login_date,
                    max(CASE WHEN "$part_event" = 'in_out_log' AND "domain" = 'release' THEN 1 ELSE 0 END) AS has_inout_rel,
                    max(CASE WHEN "$part_event" = 'in_out_log' THEN 1 ELSE 0 END) AS has_inout_all,
                    max(CASE WHEN "$part_event" = 'in_out_log' AND "domain" IS NULL THEN 1 ELSE 0 END) AS has_inout_null_domain
                FROM ta.v_event_41
                WHERE "$part_event" IN ('ta_mg_show', 'active_log', 'in_out_log')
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
    GROUP BY seq.nb_open_id
    HAVING min(CASE WHEN seq.has_inout_rel = 1 THEN seq.login_date END) IS NOT NULL
) base
WHERE ${PartDate:date}
GROUP BY date_trunc('week', base.first_login_date)
ORDER BY date_trunc('week', base.first_login_date) ASC
