-- Step 1（清洗版）：下方了（2026-11-23~2026-12-03）vs 一步两步（2024-10-01~2024-10-31）
-- 口径：全渠道、角色维度（#account_id）、统一满 D14 成熟样本
-- 清洗规则（严格双边对称）：
--   1. 首日通关 1-3（剔除垃圾量）：下方了 D1 主线通关 map_id=3；一步两步 D1 主线通关 map_id=103。
--   2. 剔除「初始号」：D2 有登录 AND D7 仍留存 AND D2-D7 主线通关去重关卡数 <= 3 AND 截至 D7 非付费。
--   3. 金额口径：双边一致纯现金充值（pay_log.payment > 0，/100.0 转元）。

WITH days_dim AS (
    SELECT d AS day_n FROM UNNEST(SEQUENCE(1, 14)) AS t(d)
),

-- ==================== 1. 下方了（v41） ====================
xf_internal_users AS (
    SELECT DISTINCT "#user_id" AS user_id
    FROM ta.user_result_cluster_41
    WHERE cluster_name = 'cohort_20260705_114557'
      AND "#user_id" IS NOT NULL
),
xf_raw_cohort AS (
    SELECT u."#account_id" AS account_id, MIN(DATE(u.create_role_time)) AS create_date
    FROM ta.v_user_41 u
    LEFT JOIN xf_internal_users i ON u."#user_id" = i.user_id
    WHERE u.domain = 'release'
      AND u."#account_id" IS NOT NULL
      AND u.create_role_time IS NOT NULL
      AND i.user_id IS NULL
    GROUP BY u."#account_id"
    HAVING MIN(DATE(u.create_role_time)) BETWEEN DATE '2026-11-23' AND DATE '2026-12-03'
),
xf_battle_d1_d7 AS (
    SELECT
        e."#account_id" AS account_id,
        MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 1
                  AND TRY_CAST(e.map_id AS BIGINT) = 3 THEN 1 ELSE 0 END) AS pass_1_3_d1,
        COUNT(DISTINCT CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 2 AND 7
                            THEN TRY_CAST(e.map_id AS BIGINT) END) AS d2_d7_pass_stages
    FROM ta.v_event_41 e
    INNER JOIN xf_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'battle_result'
      AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-09'
      AND TRY_CAST(e.battle_type AS BIGINT) = 1
      AND TRY_CAST(e.battle_result AS DOUBLE) IN (1.0, 2.0)
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 7
    GROUP BY 1
),
xf_act_raw AS (
    SELECT
        e."#account_id" AS account_id,
        DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 AS day_n
    FROM ta.v_event_41 e
    INNER JOIN xf_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'in_out_log'
      AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-16'
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
    GROUP BY 1, 2
),
xf_pay_raw AS (
    SELECT
        e."#account_id" AS account_id,
        DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 AS day_n,
        SUM(COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0) AS pay_amt
    FROM ta.v_event_41 e
    INNER JOIN xf_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'pay_log'
      AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-16'
      AND COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
    GROUP BY 1, 2
),
xf_user_flags AS (
    SELECT
        c.account_id,
        COALESCE(b.pass_1_3_d1, 0) AS pass_1_3_d1,
        COALESCE(b.d2_d7_pass_stages, 0) AS d2_d7_pass_stages,
        COALESCE(a.d2_login, 0) AS d2_login,
        COALESCE(a.d7_login, 0) AS d7_login,
        COALESCE(p.d1_d7_pay, 0.0) AS d1_d7_pay
    FROM xf_raw_cohort c
    LEFT JOIN xf_battle_d1_d7 b ON c.account_id = b.account_id
    LEFT JOIN (
        SELECT
            account_id,
            MAX(CASE WHEN day_n = 2 THEN 1 ELSE 0 END) AS d2_login,
            MAX(CASE WHEN day_n = 7 THEN 1 ELSE 0 END) AS d7_login
        FROM xf_act_raw
        WHERE day_n IN (2, 7)
        GROUP BY 1
    ) a ON c.account_id = a.account_id
    LEFT JOIN (
        SELECT account_id, SUM(pay_amt) AS d1_d7_pay
        FROM xf_pay_raw
        WHERE day_n BETWEEN 1 AND 7
        GROUP BY 1
    ) p ON c.account_id = p.account_id
),
xf_clean_cohort AS (
    SELECT account_id
    FROM xf_user_flags
    WHERE pass_1_3_d1 = 1
      AND NOT (d2_login = 1 AND d7_login = 1 AND d2_d7_pass_stages <= 3 AND d1_d7_pay = 0.0)
),
xf_base AS (
    SELECT
        (SELECT COUNT(*) FROM xf_raw_cohort) AS raw_roles,
        (SELECT COUNT(*) FROM xf_user_flags WHERE pass_1_3_d1 = 1) AS pass13_roles,
        (SELECT COUNT(*) FROM xf_user_flags WHERE pass_1_3_d1 = 1 AND d2_login = 1 AND d7_login = 1 AND d2_d7_pass_stages <= 3 AND d1_d7_pay = 0.0) AS init_roles,
        COUNT(*) AS clean_roles
    FROM xf_clean_cohort
),
xf_act AS (
    SELECT a.day_n, COUNT(DISTINCT a.account_id) AS active_roles
    FROM xf_act_raw a
    INNER JOIN xf_clean_cohort c ON a.account_id = c.account_id
    GROUP BY 1
),
xf_pay_daily AS (
    SELECT p.day_n, COUNT(DISTINCT p.account_id) AS pay_roles, SUM(p.pay_amt) AS pay_amt
    FROM xf_pay_raw p
    INNER JOIN xf_clean_cohort c ON p.account_id = c.account_id
    GROUP BY 1
),
xf_first_pay AS (
    SELECT first_pay_day AS day_n, COUNT(*) AS new_pay_roles
    FROM (
        SELECT p.account_id, MIN(p.day_n) AS first_pay_day
        FROM xf_pay_raw p
        INNER JOIN xf_clean_cohort c ON p.account_id = c.account_id
        GROUP BY 1
    ) t
    GROUP BY 1
),
xf_daily AS (
    SELECT
        '1_下方了_清洗后(26.11.23-12.03)' AS grp_name,
        d.day_n,
        b.raw_roles,
        b.pass13_roles,
        b.init_roles,
        b.clean_roles,
        COALESCE(a.active_roles, 0) AS active_roles,
        COALESCE(p.pay_roles, 0) AS pay_roles,
        COALESCE(p.pay_amt, 0.0) AS pay_amt,
        COALESCE(fp.new_pay_roles, 0) AS new_pay_roles
    FROM days_dim d
    CROSS JOIN xf_base b
    LEFT JOIN xf_act a ON d.day_n = a.day_n
    LEFT JOIN xf_pay_daily p ON d.day_n = p.day_n
    LEFT JOIN xf_first_pay fp ON d.day_n = fp.day_n
),

-- ==================== 2. 一步两步（v22） ====================
bb_raw_cohort AS (
    SELECT
        "#account_id" AS account_id,
        MIN(DATE(FROM_UNIXTIME(create_role_time))) AS create_date
    FROM ta.v_user_22
    WHERE domain = 'release'
      AND "#account_id" IS NOT NULL
      AND create_role_time IS NOT NULL
    GROUP BY "#account_id"
    HAVING MIN(DATE(FROM_UNIXTIME(create_role_time))) BETWEEN DATE '2024-10-01' AND DATE '2024-10-31'
),
bb_battle_d1_d7 AS (
    SELECT
        e."#account_id" AS account_id,
        MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 1
                  AND TRY_CAST(e.map_id AS BIGINT) = 103 THEN 1 ELSE 0 END) AS pass_1_3_d1,
        COUNT(DISTINCT CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 2 AND 7
                            THEN TRY_CAST(e.map_id AS BIGINT) END) AS d2_d7_pass_stages
    FROM ta.v_event_22 e
    INNER JOIN bb_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'battle_result'
      AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2024-10-01' AND '2024-11-06'
      AND CAST(e.battle_type AS VARCHAR) IN ('1', 'BattleSection')
      AND TRY_CAST(e.battle_result AS DOUBLE) IN (1.0, 2.0)
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 7
    GROUP BY 1
),
bb_act_raw AS (
    SELECT
        e."#account_id" AS account_id,
        DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 AS day_n
    FROM ta.v_event_22 e
    INNER JOIN bb_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'log_in_out'
      AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2024-10-01' AND '2024-11-13'
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
    GROUP BY 1, 2
),
bb_pay_raw AS (
    SELECT
        e."#account_id" AS account_id,
        DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 AS day_n,
        SUM(COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0) AS pay_amt
    FROM ta.v_event_22 e
    INNER JOIN bb_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'pay_log'
      AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2024-10-01' AND '2024-11-13'
      AND COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
    GROUP BY 1, 2
),
bb_user_flags AS (
    SELECT
        c.account_id,
        COALESCE(b.pass_1_3_d1, 0) AS pass_1_3_d1,
        COALESCE(b.d2_d7_pass_stages, 0) AS d2_d7_pass_stages,
        COALESCE(a.d2_login, 0) AS d2_login,
        COALESCE(a.d7_login, 0) AS d7_login,
        COALESCE(p.d1_d7_pay, 0.0) AS d1_d7_pay
    FROM bb_raw_cohort c
    LEFT JOIN bb_battle_d1_d7 b ON c.account_id = b.account_id
    LEFT JOIN (
        SELECT
            account_id,
            MAX(CASE WHEN day_n = 2 THEN 1 ELSE 0 END) AS d2_login,
            MAX(CASE WHEN day_n = 7 THEN 1 ELSE 0 END) AS d7_login
        FROM bb_act_raw
        WHERE day_n IN (2, 7)
        GROUP BY 1
    ) a ON c.account_id = a.account_id
    LEFT JOIN (
        SELECT account_id, SUM(pay_amt) AS d1_d7_pay
        FROM bb_pay_raw
        WHERE day_n BETWEEN 1 AND 7
        GROUP BY 1
    ) p ON c.account_id = p.account_id
),
bb_clean_cohort AS (
    SELECT account_id
    FROM bb_user_flags
    WHERE pass_1_3_d1 = 1
      AND NOT (d2_login = 1 AND d7_login = 1 AND d2_d7_pass_stages <= 3 AND d1_d7_pay = 0.0)
),
bb_base AS (
    SELECT
        (SELECT COUNT(*) FROM bb_raw_cohort) AS raw_roles,
        (SELECT COUNT(*) FROM bb_user_flags WHERE pass_1_3_d1 = 1) AS pass13_roles,
        (SELECT COUNT(*) FROM bb_user_flags WHERE pass_1_3_d1 = 1 AND d2_login = 1 AND d7_login = 1 AND d2_d7_pass_stages <= 3 AND d1_d7_pay = 0.0) AS init_roles,
        COUNT(*) AS clean_roles
    FROM bb_clean_cohort
),
bb_act AS (
    SELECT a.day_n, COUNT(DISTINCT a.account_id) AS active_roles
    FROM bb_act_raw a
    INNER JOIN bb_clean_cohort c ON a.account_id = c.account_id
    GROUP BY 1
),
bb_pay_daily AS (
    SELECT p.day_n, COUNT(DISTINCT p.account_id) AS pay_roles, SUM(p.pay_amt) AS pay_amt
    FROM bb_pay_raw p
    INNER JOIN bb_clean_cohort c ON p.account_id = c.account_id
    GROUP BY 1
),
bb_first_pay AS (
    SELECT first_pay_day AS day_n, COUNT(*) AS new_pay_roles
    FROM (
        SELECT p.account_id, MIN(p.day_n) AS first_pay_day
        FROM bb_pay_raw p
        INNER JOIN bb_clean_cohort c ON p.account_id = c.account_id
        GROUP BY 1
    ) t
    GROUP BY 1
),
bb_daily AS (
    SELECT
        '2_一步两步_清洗后(24.10.01-10.31)' AS grp_name,
        d.day_n,
        b.raw_roles,
        b.pass13_roles,
        b.init_roles,
        b.clean_roles,
        COALESCE(a.active_roles, 0) AS active_roles,
        COALESCE(p.pay_roles, 0) AS pay_roles,
        COALESCE(p.pay_amt, 0.0) AS pay_amt,
        COALESCE(fp.new_pay_roles, 0) AS new_pay_roles
    FROM days_dim d
    CROSS JOIN bb_base b
    LEFT JOIN bb_act a ON d.day_n = a.day_n
    LEFT JOIN bb_pay_daily p ON d.day_n = p.day_n
    LEFT JOIN bb_first_pay fp ON d.day_n = fp.day_n
),

-- ==================== 3. 合并计算累计与日阶梯倍率 ====================
all_daily AS (
    SELECT * FROM xf_daily
    UNION ALL
    SELECT * FROM bb_daily
),
calc1 AS (
    SELECT
        grp_name,
        day_n,
        raw_roles,
        pass13_roles,
        init_roles,
        clean_roles,
        active_roles,
        LAG(active_roles) OVER (PARTITION BY grp_name ORDER BY day_n) AS prev_active_roles,
        pay_roles,
        pay_amt,
        SUM(pay_amt) OVER (PARTITION BY grp_name ORDER BY day_n) AS cum_pay_amt,
        SUM(new_pay_roles) OVER (PARTITION BY grp_name ORDER BY day_n) AS cum_pay_roles,
        FIRST_VALUE(pay_amt) OVER (PARTITION BY grp_name ORDER BY day_n) AS d1_pay_amt
    FROM all_daily
),
calc2 AS (
    SELECT
        *,
        LAG(cum_pay_amt) OVER (PARTITION BY grp_name ORDER BY day_n) AS prev_cum_pay_amt
    FROM calc1
)

SELECT
    grp_name AS "对比组",
    day_n AS "生命周期日",
    raw_roles AS "原始新增角色数",
    pass13_roles AS "首日过1-3角色数",
    init_roles AS "剔除初始号数",
    clean_roles AS "清洗后有效角色数",
    active_roles AS "当日活跃角色数",
    ROUND(active_roles * 1.0000 / NULLIF(clean_roles, 0), 4) AS "留存率",
    ROUND(active_roles * 1.0000 / NULLIF(prev_active_roles, 0), 4) AS "留存相对转化",
    pay_roles AS "当日付费角色数",
    ROUND(pay_roles * 1.0000 / NULLIF(active_roles, 0), 4) AS "活跃付费率",
    ROUND(pay_amt * 1.0000 / NULLIF(pay_roles, 0), 2) AS "当日ARPPU",
    ROUND(pay_amt * 1.0000 / NULLIF(clean_roles, 0), 2) AS "当日增量LTV",
    ROUND(cum_pay_amt * 1.0000 / NULLIF(clean_roles, 0), 2) AS "累计LTV",
    ROUND(cum_pay_amt * 1.0000 / NULLIF(d1_pay_amt, 0), 4) AS "累计倍率",
    ROUND(cum_pay_amt * 1.0000 / NULLIF(prev_cum_pay_amt, 0), 4) AS "日阶梯倍率",
    cum_pay_roles AS "累计付费角色数",
    ROUND(cum_pay_roles * 1.0000 / NULLIF(clean_roles, 0), 4) AS "累计付费率"
FROM calc2
ORDER BY "对比组" ASC, "生命周期日" ASC
