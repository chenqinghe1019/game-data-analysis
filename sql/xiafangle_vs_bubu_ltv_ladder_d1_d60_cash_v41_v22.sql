-- 跨项目纯现金 D1~D60 LTV 绝对值与累计倍率对标（下方了 v41 S2前置前后 vs 一步两步 v22）
-- 口径说明：
--   1. 分析主体：下方了为角色维度（#user_id）；一步两步为账号维度（#account_id），两边不强行合并主体。
--   2. 金额口径：统一采用纯现金充值（pay_log.payment > 0，单位分 /100 转元，不含 token_payment，不剔除代金券充值）。
--   3. 成熟门槛：D1~D30 取满 D30 成熟样本（create_date + 29 < CURRENT_DATE）；D36~D60 取满 D60 成熟样本（create_date + 59 < CURRENT_DATE）。
--   4. 复用时按需调整下方了 server_open_time 分段日期与一步两步创角日期区间；阶梯倍率（1.xx）可在下游按相邻累计倍率相除得到。

SELECT
    u.grp_name AS "对比组",
    u.m30_users AS "满D30样本数",
    u.m60_users AS "满D60样本数",
    ROUND(p.m30_d1  * 1.0000 / NULLIF(u.m30_users, 0), 2) AS "D1_LTV",
    ROUND(p.m30_d2  * 1.0000 / NULLIF(u.m30_users, 0), 2) AS "D2_LTV",
    ROUND(p.m30_d3  * 1.0000 / NULLIF(u.m30_users, 0), 2) AS "D3_LTV",
    ROUND(p.m30_d4  * 1.0000 / NULLIF(u.m30_users, 0), 2) AS "D4_LTV",
    ROUND(p.m30_d5  * 1.0000 / NULLIF(u.m30_users, 0), 2) AS "D5_LTV",
    ROUND(p.m30_d6  * 1.0000 / NULLIF(u.m30_users, 0), 2) AS "D6_LTV",
    ROUND(p.m30_d7  * 1.0000 / NULLIF(u.m30_users, 0), 2) AS "D7_LTV",
    ROUND(p.m30_d10 * 1.0000 / NULLIF(u.m30_users, 0), 2) AS "D10_LTV",
    ROUND(p.m30_d14 * 1.0000 / NULLIF(u.m30_users, 0), 2) AS "D14_LTV",
    ROUND(p.m30_d21 * 1.0000 / NULLIF(u.m30_users, 0), 2) AS "D21_LTV",
    ROUND(p.m30_d30 * 1.0000 / NULLIF(u.m30_users, 0), 2) AS "D30_LTV",
    ROUND(p.m60_d36 * 1.0000 / NULLIF(u.m60_users, 0), 2) AS "D36_LTV",
    ROUND(p.m60_d45 * 1.0000 / NULLIF(u.m60_users, 0), 2) AS "D45_LTV",
    ROUND(p.m60_d48 * 1.0000 / NULLIF(u.m60_users, 0), 2) AS "D48_LTV",
    ROUND(p.m60_d60 * 1.0000 / NULLIF(u.m60_users, 0), 2) AS "D60_LTV",
    ROUND(p.m30_d2  * 1.0000 / NULLIF(p.m30_d1, 0), 4) AS "D2倍率",
    ROUND(p.m30_d3  * 1.0000 / NULLIF(p.m30_d1, 0), 4) AS "D3倍率",
    ROUND(p.m30_d4  * 1.0000 / NULLIF(p.m30_d1, 0), 4) AS "D4倍率",
    ROUND(p.m30_d5  * 1.0000 / NULLIF(p.m30_d1, 0), 4) AS "D5倍率",
    ROUND(p.m30_d6  * 1.0000 / NULLIF(p.m30_d1, 0), 4) AS "D6倍率",
    ROUND(p.m30_d7  * 1.0000 / NULLIF(p.m30_d1, 0), 4) AS "D7倍率",
    ROUND(p.m30_d10 * 1.0000 / NULLIF(p.m30_d1, 0), 4) AS "D10倍率",
    ROUND(p.m30_d14 * 1.0000 / NULLIF(p.m30_d1, 0), 4) AS "D14倍率",
    ROUND(p.m30_d21 * 1.0000 / NULLIF(p.m30_d1, 0), 4) AS "D21倍率",
    ROUND(p.m30_d30 * 1.0000 / NULLIF(p.m30_d1, 0), 4) AS "D30倍率",
    ROUND(p.m60_d36 * 1.0000 / NULLIF(p.m60_d1, 0), 4) AS "D36倍率",
    ROUND(p.m60_d45 * 1.0000 / NULLIF(p.m60_d1, 0), 4) AS "D45倍率",
    ROUND(p.m60_d48 * 1.0000 / NULLIF(p.m60_d1, 0), 4) AS "D48倍率",
    ROUND(p.m60_d60 * 1.0000 / NULLIF(p.m60_d1, 0), 4) AS "D60倍率"
FROM (
    SELECT
        grp_name,
        COUNT(DISTINCT user_id) AS m30_users,
        COUNT(DISTINCT CASE WHEN is_m60 = 1 THEN user_id END) AS m60_users
    FROM (
        SELECT
            "#user_id" AS user_id,
            CASE
                WHEN DATE(server_open_time) BETWEEN DATE '2026-09-01' AND DATE '2026-09-18'
                    THEN '2_下方了_前置前(32-42天进S2)'
                ELSE '1_下方了_S2前置后(25-31天进S2)'
            END AS grp_name,
            CASE WHEN DATE_ADD('day', 59, DATE(create_role_time)) < CURRENT_DATE THEN 1 ELSE 0 END AS is_m60
        FROM ta.v_user_41
        WHERE domain = 'release'
          AND "#user_id" IS NOT NULL
          AND create_role_time IS NOT NULL
          AND server_open_time IS NOT NULL
          AND DATE(server_open_time) BETWEEN DATE '2026-09-01' AND DATE '2026-11-14'
          AND DATE_ADD('day', 29, DATE(create_role_time)) < CURRENT_DATE
    ) xf_c1
    GROUP BY grp_name
) u
LEFT JOIN (
    SELECT
        c.grp_name,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 1  THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS m30_d1,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 2  THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS m30_d2,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 3  THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS m30_d3,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 4  THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS m30_d4,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 5  THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS m30_d5,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 6  THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS m30_d6,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 7  THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS m30_d7,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 10 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS m30_d10,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 14 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS m30_d14,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 21 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS m30_d21,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 30 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS m30_d30,
        SUM(CASE WHEN c.is_m60 = 1 AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 1  THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS m60_d1,
        SUM(CASE WHEN c.is_m60 = 1 AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 36 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS m60_d36,
        SUM(CASE WHEN c.is_m60 = 1 AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 45 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS m60_d45,
        SUM(CASE WHEN c.is_m60 = 1 AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 48 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS m60_d48,
        SUM(CASE WHEN c.is_m60 = 1 AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 60 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS m60_d60
    FROM ta.v_event_41 e
    INNER JOIN (
        SELECT
            "#user_id" AS user_id,
            DATE(create_role_time) AS create_date,
            CASE
                WHEN DATE(server_open_time) BETWEEN DATE '2026-09-01' AND DATE '2026-09-18'
                    THEN '2_下方了_前置前(32-42天进S2)'
                ELSE '1_下方了_S2前置后(25-31天进S2)'
            END AS grp_name,
            CASE WHEN DATE_ADD('day', 59, DATE(create_role_time)) < CURRENT_DATE THEN 1 ELSE 0 END AS is_m60
        FROM ta.v_user_41
        WHERE domain = 'release'
          AND "#user_id" IS NOT NULL
          AND create_role_time IS NOT NULL
          AND server_open_time IS NOT NULL
          AND DATE(server_open_time) BETWEEN DATE '2026-09-01' AND DATE '2026-11-14'
          AND DATE_ADD('day', 29, DATE(create_role_time)) < CURRENT_DATE
    ) c
        ON e."#user_id" = c.user_id
    WHERE e."$part_event" = 'pay_log'
      AND e.domain = 'release'
      AND e."$part_date" >= '2026-09-01'
      AND e."$part_date" < CAST(CURRENT_DATE AS VARCHAR)
      AND COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 60
    GROUP BY c.grp_name
) p
    ON u.grp_name = p.grp_name

UNION ALL

SELECT
    '3_一步两步(24.08-12)' AS "对比组",
    u.new_users AS "满D30样本数",
    u.new_users AS "满D60样本数",
    ROUND(p.d1  * 1.0000 / NULLIF(u.new_users, 0), 2) AS "D1_LTV",
    ROUND(p.d2  * 1.0000 / NULLIF(u.new_users, 0), 2) AS "D2_LTV",
    ROUND(p.d3  * 1.0000 / NULLIF(u.new_users, 0), 2) AS "D3_LTV",
    ROUND(p.d4  * 1.0000 / NULLIF(u.new_users, 0), 2) AS "D4_LTV",
    ROUND(p.d5  * 1.0000 / NULLIF(u.new_users, 0), 2) AS "D5_LTV",
    ROUND(p.d6  * 1.0000 / NULLIF(u.new_users, 0), 2) AS "D6_LTV",
    ROUND(p.d7  * 1.0000 / NULLIF(u.new_users, 0), 2) AS "D7_LTV",
    ROUND(p.d10 * 1.0000 / NULLIF(u.new_users, 0), 2) AS "D10_LTV",
    ROUND(p.d14 * 1.0000 / NULLIF(u.new_users, 0), 2) AS "D14_LTV",
    ROUND(p.d21 * 1.0000 / NULLIF(u.new_users, 0), 2) AS "D21_LTV",
    ROUND(p.d30 * 1.0000 / NULLIF(u.new_users, 0), 2) AS "D30_LTV",
    ROUND(p.d36 * 1.0000 / NULLIF(u.new_users, 0), 2) AS "D36_LTV",
    ROUND(p.d45 * 1.0000 / NULLIF(u.new_users, 0), 2) AS "D45_LTV",
    ROUND(p.d48 * 1.0000 / NULLIF(u.new_users, 0), 2) AS "D48_LTV",
    ROUND(p.d60 * 1.0000 / NULLIF(u.new_users, 0), 2) AS "D60_LTV",
    ROUND(p.d2  * 1.0000 / NULLIF(p.d1, 0), 4) AS "D2倍率",
    ROUND(p.d3  * 1.0000 / NULLIF(p.d1, 0), 4) AS "D3倍率",
    ROUND(p.d4  * 1.0000 / NULLIF(p.d1, 0), 4) AS "D4倍率",
    ROUND(p.d5  * 1.0000 / NULLIF(p.d1, 0), 4) AS "D5倍率",
    ROUND(p.d6  * 1.0000 / NULLIF(p.d1, 0), 4) AS "D6倍率",
    ROUND(p.d7  * 1.0000 / NULLIF(p.d1, 0), 4) AS "D7倍率",
    ROUND(p.d10 * 1.0000 / NULLIF(p.d1, 0), 4) AS "D10倍率",
    ROUND(p.d14 * 1.0000 / NULLIF(p.d1, 0), 4) AS "D14倍率",
    ROUND(p.d21 * 1.0000 / NULLIF(p.d1, 0), 4) AS "D21倍率",
    ROUND(p.d30 * 1.0000 / NULLIF(p.d1, 0), 4) AS "D30倍率",
    ROUND(p.d36 * 1.0000 / NULLIF(p.d1, 0), 4) AS "D36倍率",
    ROUND(p.d45 * 1.0000 / NULLIF(p.d1, 0), 4) AS "D45倍率",
    ROUND(p.d48 * 1.0000 / NULLIF(p.d1, 0), 4) AS "D48倍率",
    ROUND(p.d60 * 1.0000 / NULLIF(p.d1, 0), 4) AS "D60倍率"
FROM (
    SELECT COUNT(DISTINCT "#account_id") AS new_users
    FROM ta.v_user_22
    WHERE domain = 'release'
      AND create_role_time IS NOT NULL
      AND DATE(FROM_UNIXTIME(create_role_time)) BETWEEN DATE '2024-08-01' AND DATE '2024-12-31'
) u
CROSS JOIN (
    SELECT
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 1  THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS d1,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 2  THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS d2,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 3  THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS d3,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 4  THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS d4,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 5  THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS d5,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 6  THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS d6,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 7  THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS d7,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 10 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS d10,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 14 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS d14,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 21 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS d21,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 30 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS d30,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 36 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS d36,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 45 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS d45,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 48 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS d48,
        SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 60 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS d60
    FROM ta.v_event_22 e
    INNER JOIN (
        SELECT
            "#account_id" AS account_id,
            DATE(FROM_UNIXTIME(create_role_time)) AS create_date
        FROM ta.v_user_22
        WHERE domain = 'release'
          AND create_role_time IS NOT NULL
          AND DATE(FROM_UNIXTIME(create_role_time)) BETWEEN DATE '2024-08-01' AND DATE '2024-12-31'
    ) c
        ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'pay_log'
      AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2024-08-01' AND '2025-03-02'
      AND COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 60
) p

ORDER BY "对比组" ASC
