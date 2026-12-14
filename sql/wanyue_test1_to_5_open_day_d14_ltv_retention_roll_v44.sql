-- =============================================================================
-- 弯月勇者（数数项目 44）：1测~5测 开服后 D1~D14 分层 LTV、滚服贡献LTV、留存率、滚服率、滚服付费率
-- -----------------------------------------------------------------------------
-- 1. 测试期次定义（按开服日 server_open_date 归属，仅正式服 domain = 'release'）：
--    - 1测：2026-06-01 ~ 2026-06-03 | 微信小游戏 | ad_platform = 'bytedance', channel_id = '3057310'
--    - 2测：2026-08-29 ~ 2026-09-02 | 微信小游戏 | ad_platform = 'bytedance', channel_id = '3057310'
--    - 3测：2026-10-26 ~ 2026-10-28 | 微信小游戏 | ad_platform = 'bytedance', channel_id = '3057310'
--    - 4测：2026-11-21 ~ 2026-11-26 | 微信小游戏 | ad_platform = 'bytedance', channel_id = '3057310'
--    - 5测：2026-12-01 ~ 2026-12-04 | 抖音小游戏 | ad_platform = 'bytedance', channel_id = '3057315'
-- 2. 核心口径（现金充值 payment > 0 无内充号，内充仅走代币）：
--    - 样本主体：开服当日创角角色（create_date = server_open_date），主体为 #account_id。
--    - 首日付费分层：创角当日 pay_log 正向 payment / 100.0000，分 0/(0,6]/(6,30]/(30,100]/(100,300]/(300,500]/(500,1000]/>1000，并含「汇总」行。
--    - 成熟样本：对开服第 N 天（N=1..14），仅统计 DATE_ADD('day', N-1, server_open_date) <= DATE_ADD('day', -1, CURRENT_DATE) 的成熟角色。
--    - 累计LTV：本角色在开服 D1~DN 累计正向现金充值（元） / 成熟角色数。
--    - 滚服贡献LTV：同一 nb_open_id 在本角色创角后于其他区服新建的滚服角色，截至本角色开服第 N 天产生的累计正向现金充值（元） / 成熟角色数。
--    - 含滚服总LTV：累计LTV + 滚服贡献LTV。
--    - 滚服LTV占比：滚服贡献LTV / 含滚服总LTV。
--    - 留存率：开服第 N 天当天有 in_out_log 登录的成熟角色数 / 成熟角色数。
--    - 滚服率：截至开服第 N 天已滚服的成熟角色数 / 成熟角色数。
--    - 滚服付费率：截至开服第 N 天已滚服且在滚服新角色上产生正向付费的成熟角色数 / 截至开服第 N 天已滚服的成熟角色数。
-- =============================================================================

SELECT
    res."测试期次",
    res."平台",
    res."首日付费分层",
    res."开服天数",
    res."成熟角色数",
    CAST(ROUND(res.cum_pay_amt * 1.0000 / NULLIF(res."成熟角色数", 0), 2) AS DECIMAL(18, 2)) AS "累计LTV",
    CAST(ROUND(res.cum_roll_pay_amt * 1.0000 / NULLIF(res."成熟角色数", 0), 2) AS DECIMAL(18, 2)) AS "滚服贡献LTV",
    CAST(ROUND((res.cum_pay_amt + res.cum_roll_pay_amt) * 1.0000 / NULLIF(res."成熟角色数", 0), 2) AS DECIMAL(18, 2)) AS "含滚服总LTV",
    CAST(ROUND(res.cum_roll_pay_amt * 1.0000 / NULLIF(res.cum_pay_amt + res.cum_roll_pay_amt, 0), 4) AS DECIMAL(18, 4)) AS "滚服LTV占比",
    CAST(ROUND(res.retained_cnt * 1.0000 / NULLIF(res."成熟角色数", 0), 4) AS DECIMAL(18, 4)) AS "留存率",
    res."滚服人数",
    CAST(ROUND(res."滚服人数" * 1.0000 / NULLIF(res."成熟角色数", 0), 4) AS DECIMAL(18, 4)) AS "滚服率",
    res."滚服付费人数",
    CAST(ROUND(res."滚服付费人数" * 1.0000 / NULLIF(res."滚服人数", 0), 4) AS DECIMAL(18, 4)) AS "滚服付费率"
FROM (
    SELECT
        base.test_batch AS "测试期次",
        base.batch_sort,
        base.platform_name AS "平台",
        CASE WHEN GROUPING(base.pay_tier) = 1 THEN '汇总' ELSE base.pay_tier END AS "首日付费分层",
        CASE WHEN GROUPING(base.pay_tier) = 1 THEN 0 ELSE MIN(base.tier_sort) END AS tier_sort,
        base.open_day AS "开服天数",
        COUNT(DISTINCT base.account_id) AS "成熟角色数",
        SUM(base.cum_pay_amt) AS cum_pay_amt,
        SUM(base.cum_roll_pay_amt) AS cum_roll_pay_amt,
        COUNT(DISTINCT CASE WHEN base.is_retained = 1 THEN base.account_id END) AS retained_cnt,
        COUNT(DISTINCT CASE WHEN base.is_rolled = 1 THEN base.account_id END) AS "滚服人数",
        COUNT(DISTINCT CASE WHEN base.is_roll_paid = 1 THEN base.account_id END) AS "滚服付费人数"
    FROM (
        SELECT
            c.test_batch,
            c.batch_sort,
            c.platform_name,
            c.account_id,
            c.server_open_date,
            CASE
                WHEN COALESCE(fp.first_day_pay, 0) <= 0 THEN '0'
                WHEN fp.first_day_pay <= 6 THEN '(0,6]'
                WHEN fp.first_day_pay <= 30 THEN '(6,30]'
                WHEN fp.first_day_pay <= 100 THEN '(30,100]'
                WHEN fp.first_day_pay <= 300 THEN '(100,300]'
                WHEN fp.first_day_pay <= 500 THEN '(300,500]'
                WHEN fp.first_day_pay <= 1000 THEN '(500,1000]'
                ELSE '>1000'
            END AS pay_tier,
            CASE
                WHEN COALESCE(fp.first_day_pay, 0) <= 0 THEN 1
                WHEN fp.first_day_pay <= 6 THEN 2
                WHEN fp.first_day_pay <= 30 THEN 3
                WHEN fp.first_day_pay <= 100 THEN 4
                WHEN fp.first_day_pay <= 300 THEN 5
                WHEN fp.first_day_pay <= 500 THEN 6
                WHEN fp.first_day_pay <= 1000 THEN 7
                ELSE 8
            END AS tier_sort,
            d.open_day,
            COALESCE(pay_agg.cum_pay_amt, 0) AS cum_pay_amt,
            COALESCE(roll_pay_agg.cum_roll_pay_amt, 0) AS cum_roll_pay_amt,
            CASE WHEN act.account_id IS NOT NULL THEN 1 ELSE 0 END AS is_retained,
            CASE
                WHEN r.first_roll_date IS NOT NULL
                 AND r.first_roll_date <= DATE_ADD('day', d.open_day - 1, c.server_open_date)
                THEN 1 ELSE 0
            END AS is_rolled,
            CASE
                WHEN r.first_roll_pay_date IS NOT NULL
                 AND r.first_roll_pay_date <= DATE_ADD('day', d.open_day - 1, c.server_open_date)
                THEN 1 ELSE 0
            END AS is_roll_paid
        FROM (
            -- 1. 圈选 1测~5测 正式服开服当日创角角色
            SELECT
                u.account_id,
                u.nb_open_id,
                u.region_id,
                u.create_ts,
                u.create_date,
                u.server_open_date,
                CASE
                    WHEN u.server_open_date BETWEEN DATE '2026-06-01' AND DATE '2026-06-03' AND u.channel_id = '3057310' THEN '1测'
                    WHEN u.server_open_date BETWEEN DATE '2026-08-29' AND DATE '2026-09-02' AND u.channel_id = '3057310' THEN '2测'
                    WHEN u.server_open_date BETWEEN DATE '2026-10-26' AND DATE '2026-10-28' AND u.channel_id = '3057310' THEN '3测'
                    WHEN u.server_open_date BETWEEN DATE '2026-11-21' AND DATE '2026-11-26' AND u.channel_id = '3057310' THEN '4测'
                    WHEN u.server_open_date BETWEEN DATE '2026-12-01' AND DATE '2026-12-04' AND u.channel_id = '3057315' THEN '5测'
                END AS test_batch,
                CASE
                    WHEN u.server_open_date BETWEEN DATE '2026-06-01' AND DATE '2026-06-03' AND u.channel_id = '3057310' THEN 1
                    WHEN u.server_open_date BETWEEN DATE '2026-08-29' AND DATE '2026-09-02' AND u.channel_id = '3057310' THEN 2
                    WHEN u.server_open_date BETWEEN DATE '2026-10-26' AND DATE '2026-10-28' AND u.channel_id = '3057310' THEN 3
                    WHEN u.server_open_date BETWEEN DATE '2026-11-21' AND DATE '2026-11-26' AND u.channel_id = '3057310' THEN 4
                    WHEN u.server_open_date BETWEEN DATE '2026-12-01' AND DATE '2026-12-04' AND u.channel_id = '3057315' THEN 5
                END AS batch_sort,
                CASE
                    WHEN u.channel_id = '3057315' THEN '抖音小游戏'
                    ELSE '微信小游戏'
                END AS platform_name
            FROM (
                SELECT
                    CAST(v."#account_id" AS VARCHAR) AS account_id,
                    CAST(v."nb_open_id" AS VARCHAR) AS nb_open_id,
                    COALESCE(CAST(v."region_id" AS VARCHAR), '') AS region_id,
                    CAST(v."channel_id" AS VARCHAR) AS channel_id,
                    COALESCE(
                        TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS TIMESTAMP),
                        FROM_UNIXTIME(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS DOUBLE))
                    ) AS create_ts,
                    COALESCE(
                        DATE(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS TIMESTAMP)),
                        DATE(FROM_UNIXTIME(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS DOUBLE)))
                    ) AS create_date,
                    COALESCE(
                        DATE(TRY_CAST(CAST(v."server_open_time" AS VARCHAR) AS TIMESTAMP)),
                        DATE(FROM_UNIXTIME(TRY_CAST(CAST(v."server_open_time" AS VARCHAR) AS DOUBLE)))
                    ) AS server_open_date
                FROM ta.v_user_44 v
                WHERE v."domain" = 'release'
                  AND v."#account_id" IS NOT NULL
                  AND v."create_role_time" IS NOT NULL
                  AND v."server_open_time" IS NOT NULL
                  AND v."ad_platform" = 'bytedance'
                  AND CAST(v."channel_id" AS VARCHAR) IN ('3057310', '3057315')
            ) u
            WHERE u.create_date = u.server_open_date
              AND (
                  (u.server_open_date BETWEEN DATE '2026-06-01' AND DATE '2026-06-03' AND u.channel_id = '3057310')
                  OR (u.server_open_date BETWEEN DATE '2026-08-29' AND DATE '2026-09-02' AND u.channel_id = '3057310')
                  OR (u.server_open_date BETWEEN DATE '2026-10-26' AND DATE '2026-10-28' AND u.channel_id = '3057310')
                  OR (u.server_open_date BETWEEN DATE '2026-11-21' AND DATE '2026-11-26' AND u.channel_id = '3057310')
                  OR (u.server_open_date BETWEEN DATE '2026-12-01' AND DATE '2026-12-04' AND u.channel_id = '3057315')
              )
        ) c

        -- 2. 展开 D1~D14 观察日，并严格按分日成熟条件过滤
        INNER JOIN (
            SELECT open_day
            FROM UNNEST(SEQUENCE(1, 14)) AS t(open_day)
        ) d
            ON DATE_ADD('day', d.open_day - 1, c.server_open_date) <= DATE_ADD('day', -1, CURRENT_DATE)

        -- 3. 首日付费（创角当日正向现金充值，单位元）
        LEFT JOIN (
            SELECT
                CAST(p."#account_id" AS VARCHAR) AS account_id,
                DATE(p."#event_time") AS pay_date,
                SUM(COALESCE(TRY_CAST(p."payment" AS DOUBLE), 0)) / 100.0000 AS first_day_pay
            FROM ta.v_event_44 p
            WHERE p."$part_event" = 'pay_log'
              AND p."#account_id" IS NOT NULL
              AND COALESCE(TRY_CAST(p."payment" AS DOUBLE), 0) > 0
              AND (
                  p."$part_date" BETWEEN '2026-06-01' AND '2026-06-03'
                  OR p."$part_date" BETWEEN '2026-08-29' AND '2026-09-02'
                  OR p."$part_date" BETWEEN '2026-10-26' AND '2026-10-28'
                  OR p."$part_date" BETWEEN '2026-11-21' AND '2026-11-26'
                  OR p."$part_date" BETWEEN '2026-12-01' AND '2026-12-04'
              )
            GROUP BY
                CAST(p."#account_id" AS VARCHAR),
                DATE(p."#event_time")
        ) fp
            ON fp.account_id = c.account_id
           AND fp.pay_date = c.create_date

        -- 4. 本角色截至开服第 N 天的累计付费
        LEFT JOIN (
            SELECT
                pd.account_id,
                d1.open_day,
                SUM(pd.day_pay) AS cum_pay_amt
            FROM (
                SELECT
                    CAST(p."#account_id" AS VARCHAR) AS account_id,
                    DATE(p."#event_time") AS pay_date,
                    SUM(COALESCE(TRY_CAST(p."payment" AS DOUBLE), 0)) / 100.0000 AS day_pay
                FROM ta.v_event_44 p
                WHERE p."$part_event" = 'pay_log'
                  AND p."#account_id" IS NOT NULL
                  AND COALESCE(TRY_CAST(p."payment" AS DOUBLE), 0) > 0
                  AND (
                      p."$part_date" BETWEEN '2026-06-01' AND '2026-06-16'
                      OR p."$part_date" BETWEEN '2026-08-29' AND '2026-09-15'
                      OR p."$part_date" BETWEEN '2026-10-26' AND '2026-11-10'
                      OR p."$part_date" BETWEEN '2026-11-21' AND '2026-12-17'
                  )
                GROUP BY
                    CAST(p."#account_id" AS VARCHAR),
                    DATE(p."#event_time")
            ) pd
            INNER JOIN (
                SELECT
                    CAST(v."#account_id" AS VARCHAR) AS account_id,
                    COALESCE(
                        DATE(TRY_CAST(CAST(v."server_open_time" AS VARCHAR) AS TIMESTAMP)),
                        DATE(FROM_UNIXTIME(TRY_CAST(CAST(v."server_open_time" AS VARCHAR) AS DOUBLE)))
                    ) AS server_open_date
                FROM ta.v_user_44 v
                WHERE v."domain" = 'release'
                  AND v."#account_id" IS NOT NULL
                  AND v."server_open_time" IS NOT NULL
                  AND v."ad_platform" = 'bytedance'
                  AND CAST(v."channel_id" AS VARCHAR) IN ('3057310', '3057315')
            ) u_open
                ON u_open.account_id = pd.account_id
            INNER JOIN (
                SELECT open_day
                FROM UNNEST(SEQUENCE(1, 14)) AS t(open_day)
            ) d1
                ON pd.pay_date >= u_open.server_open_date
               AND pd.pay_date <= DATE_ADD('day', d1.open_day - 1, u_open.server_open_date)
            GROUP BY
                pd.account_id,
                d1.open_day
        ) pay_agg
            ON pay_agg.account_id = c.account_id
           AND pay_agg.open_day = d.open_day

        -- 5. 滚服贡献累计付费（本角色创角后滚服去其他区服新建的角色，截至本角色开服第 N 天的累计正向付费）
        LEFT JOIN (
            SELECT
                rpd.account_id,
                d2.open_day,
                SUM(rpd.roll_day_pay) AS cum_roll_pay_amt
            FROM (
                SELECT
                    u1.account_id,
                    u1.server_open_date,
                    rp_daily.pay_date,
                    SUM(rp_daily.day_pay) AS roll_day_pay
                FROM (
                    SELECT
                        CAST(v."#account_id" AS VARCHAR) AS account_id,
                        CAST(v."nb_open_id" AS VARCHAR) AS nb_open_id,
                        COALESCE(CAST(v."region_id" AS VARCHAR), '') AS region_id,
                        COALESCE(
                            TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS TIMESTAMP),
                            FROM_UNIXTIME(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS DOUBLE))
                        ) AS create_ts,
                        COALESCE(
                            DATE(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS TIMESTAMP)),
                            DATE(FROM_UNIXTIME(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS DOUBLE)))
                        ) AS create_date,
                        COALESCE(
                            DATE(TRY_CAST(CAST(v."server_open_time" AS VARCHAR) AS TIMESTAMP)),
                            DATE(FROM_UNIXTIME(TRY_CAST(CAST(v."server_open_time" AS VARCHAR) AS DOUBLE)))
                        ) AS server_open_date,
                        CAST(v."channel_id" AS VARCHAR) AS channel_id
                    FROM ta.v_user_44 v
                    WHERE v."domain" = 'release'
                      AND v."#account_id" IS NOT NULL
                      AND v."nb_open_id" IS NOT NULL
                      AND v."create_role_time" IS NOT NULL
                      AND v."server_open_time" IS NOT NULL
                      AND v."ad_platform" = 'bytedance'
                      AND CAST(v."channel_id" AS VARCHAR) IN ('3057310', '3057315')
                ) u1
                INNER JOIN (
                    SELECT
                        CAST(v."#account_id" AS VARCHAR) AS account_id,
                        CAST(v."nb_open_id" AS VARCHAR) AS nb_open_id,
                        COALESCE(CAST(v."region_id" AS VARCHAR), '') AS region_id,
                        COALESCE(
                            TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS TIMESTAMP),
                            FROM_UNIXTIME(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS DOUBLE))
                        ) AS create_ts,
                        COALESCE(
                            DATE(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS TIMESTAMP)),
                            DATE(FROM_UNIXTIME(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS DOUBLE)))
                        ) AS create_date
                    FROM ta.v_user_44 v
                    WHERE v."domain" = 'release'
                      AND v."#account_id" IS NOT NULL
                      AND v."nb_open_id" IS NOT NULL
                      AND v."create_role_time" IS NOT NULL
                ) u2
                    ON u2.nb_open_id = u1.nb_open_id
                   AND u2.account_id <> u1.account_id
                   AND u2.create_ts > u1.create_ts
                   AND (u1.region_id = '' OR u2.region_id = '' OR u2.region_id <> u1.region_id)
                   AND u2.create_date <= DATE_ADD('day', 13, u1.server_open_date)
                INNER JOIN (
                    SELECT
                        CAST(p."#account_id" AS VARCHAR) AS account_id,
                        DATE(p."#event_time") AS pay_date,
                        SUM(COALESCE(TRY_CAST(p."payment" AS DOUBLE), 0)) / 100.0000 AS day_pay
                    FROM ta.v_event_44 p
                    WHERE p."$part_event" = 'pay_log'
                      AND p."#account_id" IS NOT NULL
                      AND COALESCE(TRY_CAST(p."payment" AS DOUBLE), 0) > 0
                      AND (
                          p."$part_date" BETWEEN '2026-06-01' AND '2026-06-16'
                          OR p."$part_date" BETWEEN '2026-08-29' AND '2026-09-15'
                          OR p."$part_date" BETWEEN '2026-10-26' AND '2026-11-10'
                          OR p."$part_date" BETWEEN '2026-11-21' AND '2026-12-17'
                      )
                    GROUP BY
                        CAST(p."#account_id" AS VARCHAR),
                        DATE(p."#event_time")
                ) rp_daily
                    ON rp_daily.account_id = u2.account_id
                   AND rp_daily.pay_date >= u2.create_date
                   AND rp_daily.pay_date <= DATE_ADD('day', 13, u1.server_open_date)
                WHERE u1.create_date = u1.server_open_date
                  AND (
                      (u1.server_open_date BETWEEN DATE '2026-06-01' AND DATE '2026-06-03' AND u1.channel_id = '3057310')
                      OR (u1.server_open_date BETWEEN DATE '2026-08-29' AND DATE '2026-09-02' AND u1.channel_id = '3057310')
                      OR (u1.server_open_date BETWEEN DATE '2026-10-26' AND DATE '2026-10-28' AND u1.channel_id = '3057310')
                      OR (u1.server_open_date BETWEEN DATE '2026-11-21' AND DATE '2026-11-26' AND u1.channel_id = '3057310')
                      OR (u1.server_open_date BETWEEN DATE '2026-12-01' AND DATE '2026-12-04' AND u1.channel_id = '3057315')
                  )
                GROUP BY
                    u1.account_id,
                    u1.server_open_date,
                    rp_daily.pay_date
            ) rpd
            INNER JOIN (
                SELECT open_day
                FROM UNNEST(SEQUENCE(1, 14)) AS t(open_day)
            ) d2
                ON rpd.pay_date >= rpd.server_open_date
               AND rpd.pay_date <= DATE_ADD('day', d2.open_day - 1, rpd.server_open_date)
            GROUP BY
                rpd.account_id,
                d2.open_day
        ) roll_pay_agg
            ON roll_pay_agg.account_id = c.account_id
           AND roll_pay_agg.open_day = d.open_day

        -- 6. 开服第 N 天活跃留存（in_out_log 按角色+日期去重）
        LEFT JOIN (
            SELECT
                CAST(e."#account_id" AS VARCHAR) AS account_id,
                DATE(e."#event_time") AS act_date
            FROM ta.v_event_44 e
            WHERE e."$part_event" = 'in_out_log'
              AND e."#account_id" IS NOT NULL
              AND (
                  e."$part_date" BETWEEN '2026-06-01' AND '2026-06-16'
                  OR e."$part_date" BETWEEN '2026-08-29' AND '2026-09-15'
                  OR e."$part_date" BETWEEN '2026-10-26' AND '2026-11-10'
                  OR e."$part_date" BETWEEN '2026-11-21' AND '2026-12-17'
              )
            GROUP BY
                CAST(e."#account_id" AS VARCHAR),
                DATE(e."#event_time")
        ) act
            ON act.account_id = c.account_id
           AND act.act_date = DATE_ADD('day', d.open_day - 1, c.server_open_date)

        -- 7. 滚服人数与滚服付费人数
        LEFT JOIN (
            SELECT
                u1.account_id,
                MIN(u2.create_date) AS first_roll_date,
                MIN(rp.first_pay_date) AS first_roll_pay_date
            FROM (
                SELECT
                    CAST(v."#account_id" AS VARCHAR) AS account_id,
                    CAST(v."nb_open_id" AS VARCHAR) AS nb_open_id,
                    COALESCE(CAST(v."region_id" AS VARCHAR), '') AS region_id,
                    COALESCE(
                        TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS TIMESTAMP),
                        FROM_UNIXTIME(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS DOUBLE))
                    ) AS create_ts,
                    COALESCE(
                        DATE(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS TIMESTAMP)),
                        DATE(FROM_UNIXTIME(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS DOUBLE)))
                    ) AS create_date,
                    COALESCE(
                        DATE(TRY_CAST(CAST(v."server_open_time" AS VARCHAR) AS TIMESTAMP)),
                        DATE(FROM_UNIXTIME(TRY_CAST(CAST(v."server_open_time" AS VARCHAR) AS DOUBLE)))
                    ) AS server_open_date,
                    CAST(v."channel_id" AS VARCHAR) AS channel_id
                FROM ta.v_user_44 v
                WHERE v."domain" = 'release'
                  AND v."#account_id" IS NOT NULL
                  AND v."nb_open_id" IS NOT NULL
                  AND v."create_role_time" IS NOT NULL
                  AND v."server_open_time" IS NOT NULL
                  AND v."ad_platform" = 'bytedance'
                  AND CAST(v."channel_id" AS VARCHAR) IN ('3057310', '3057315')
            ) u1
            INNER JOIN (
                SELECT
                    CAST(v."#account_id" AS VARCHAR) AS account_id,
                    CAST(v."nb_open_id" AS VARCHAR) AS nb_open_id,
                    COALESCE(CAST(v."region_id" AS VARCHAR), '') AS region_id,
                    COALESCE(
                        TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS TIMESTAMP),
                        FROM_UNIXTIME(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS DOUBLE))
                    ) AS create_ts,
                    COALESCE(
                        DATE(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS TIMESTAMP)),
                        DATE(FROM_UNIXTIME(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS DOUBLE)))
                    ) AS create_date
                FROM ta.v_user_44 v
                WHERE v."domain" = 'release'
                  AND v."#account_id" IS NOT NULL
                  AND v."nb_open_id" IS NOT NULL
                  AND v."create_role_time" IS NOT NULL
            ) u2
                ON u2.nb_open_id = u1.nb_open_id
               AND u2.account_id <> u1.account_id
               AND u2.create_ts > u1.create_ts
               AND (u1.region_id = '' OR u2.region_id = '' OR u2.region_id <> u1.region_id)
               AND u2.create_date <= DATE_ADD('day', 13, u1.server_open_date)
            LEFT JOIN (
                SELECT
                    CAST(p."#account_id" AS VARCHAR) AS account_id,
                    MIN(DATE(p."#event_time")) AS first_pay_date
                FROM ta.v_event_44 p
                WHERE p."$part_event" = 'pay_log'
                  AND p."#account_id" IS NOT NULL
                  AND COALESCE(TRY_CAST(p."payment" AS DOUBLE), 0) > 0
                  AND (
                      p."$part_date" BETWEEN '2026-06-01' AND '2026-06-16'
                      OR p."$part_date" BETWEEN '2026-08-29' AND '2026-09-15'
                      OR p."$part_date" BETWEEN '2026-10-26' AND '2026-11-10'
                      OR p."$part_date" BETWEEN '2026-11-21' AND '2026-12-17'
                  )
                GROUP BY CAST(p."#account_id" AS VARCHAR)
            ) rp
                ON rp.account_id = u2.account_id
               AND rp.first_pay_date >= u2.create_date
               AND rp.first_pay_date <= DATE_ADD('day', 13, u1.server_open_date)
            WHERE u1.create_date = u1.server_open_date
              AND (
                  (u1.server_open_date BETWEEN DATE '2026-06-01' AND DATE '2026-06-03' AND u1.channel_id = '3057310')
                  OR (u1.server_open_date BETWEEN DATE '2026-08-29' AND DATE '2026-09-02' AND u1.channel_id = '3057310')
                  OR (u1.server_open_date BETWEEN DATE '2026-10-26' AND DATE '2026-10-28' AND u1.channel_id = '3057310')
                  OR (u1.server_open_date BETWEEN DATE '2026-11-21' AND DATE '2026-11-26' AND u1.channel_id = '3057310')
                  OR (u1.server_open_date BETWEEN DATE '2026-12-01' AND DATE '2026-12-04' AND u1.channel_id = '3057315')
              )
            GROUP BY u1.account_id
        ) r
            ON r.account_id = c.account_id
    ) base
    GROUP BY GROUPING SETS (
        (base.test_batch, base.batch_sort, base.platform_name, base.open_day),
        (base.test_batch, base.batch_sort, base.platform_name, base.pay_tier, base.open_day)
    )
) res
ORDER BY
    res.batch_sort,
    res.tier_sort,
    res."开服天数";
