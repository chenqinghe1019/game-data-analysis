-- 一步两步 v22；6-7月新增；创角日及后两自然日，每角色仅一条指标。
-- 分母为前三天通关1-3且D7留存且D3-D7首次通关至少4关的新增角色（创角日为D1，创角后第6个自然日活跃）；无记录保留 NULL；不分月份、天数，不预设区间。
WITH users AS (
    SELECT "#account_id", MIN(FROM_UNIXTIME(create_role_time)) AS create_time
    FROM ta.v_user_22
    WHERE domain = 'release' AND create_role_time IS NOT NULL
    GROUP BY 1
), new_cohort AS (
    SELECT *, DATE(create_time) AS create_date
    FROM users
    WHERE DATE(create_time) BETWEEN DATE '2026-06-01' AND DATE '2026-07-31'
), retained AS (
    SELECT DISTINCT c."#account_id"
    FROM new_cohort c
    JOIN ta.v_event_22 e ON e."#account_id" = c."#account_id"
    WHERE e."$part_event" = 'log_in_out'
      AND e."$part_date" BETWEEN '2026-06-07' AND '2026-08-06'
      AND DATE(e."$part_date") = DATE_ADD('day', 6, c.create_date)
), passed_103 AS (
    SELECT DISTINCT c."#account_id"
    FROM new_cohort c
    JOIN retained r ON c."#account_id" = r."#account_id"
    JOIN ta.v_event_22 e ON e."#account_id" = c."#account_id"
    WHERE e."$part_event" = 'battle_result'
      AND e."$part_date" BETWEEN '2026-06-01' AND '2026-08-02'
      AND e."#event_time" >= c.create_time
      AND DATE_DIFF('day', c.create_date, DATE(e."$part_date")) BETWEEN 0 AND 2
      AND CAST(e.battle_type AS VARCHAR) IN ('1', 'BattleSection')
      AND TRY_CAST(e.map_id AS BIGINT) = 103
      AND TRY_CAST(e.battle_result AS BIGINT) IN (1, 2)
), progressed AS (
    -- D3至D7（含首尾）至少首次通关4个不同主线关卡，排除重复通关。
    SELECT "#account_id"
    FROM (
        SELECT c."#account_id", TRY_CAST(e.map_id AS BIGINT) AS map_id,
               MIN(DATE_DIFF('day', c.create_date, DATE(e."$part_date"))) AS first_pass_day
        FROM new_cohort c
        JOIN passed_103 p ON c."#account_id" = p."#account_id"
        JOIN ta.v_event_22 e ON e."#account_id" = c."#account_id"
        WHERE e."$part_event" = 'battle_result'
          AND e."$part_date" BETWEEN '2026-06-01' AND '2026-08-06'
          AND e."#event_time" >= c.create_time
          AND DATE_DIFF('day', c.create_date, DATE(e."$part_date")) BETWEEN 0 AND 6
          AND CAST(e.battle_type AS VARCHAR) IN ('1', 'BattleSection')
          AND TRY_CAST(e.map_id AS BIGINT) > 101
          AND TRY_CAST(e.battle_result AS BIGINT) IN (1, 2)
        GROUP BY 1, 2
    ) t
    WHERE first_pass_day BETWEEN 2 AND 6
    GROUP BY 1
    HAVING COUNT(*) >= 4
), cohort AS (
    SELECT c.*
    FROM new_cohort c
    JOIN passed_103 p ON c."#account_id" = p."#account_id"
    JOIN progressed g ON c."#account_id" = g."#account_id"
), events AS (
    SELECT e.*
    FROM ta.v_event_22 e
    JOIN cohort c ON e."#account_id" = c."#account_id"
    WHERE e."$part_date" BETWEEN '2026-06-01' AND '2026-08-02'
      AND e."#event_time" >= c.create_time
      AND DATE_DIFF('day', c.create_date, DATE(e."$part_date")) BETWEEN 0 AND 2
      AND e."$part_event" IN ('battle_result')
), metric AS (
    SELECT "#account_id", MAX(TRY_CAST(map_id AS BIGINT)) AS metric_value
    FROM events
    WHERE "$part_event" = 'battle_result' AND CAST(battle_type AS VARCHAR) IN ('1', 'BattleSection') AND TRY_CAST(map_id AS BIGINT) > 101 AND TRY_CAST(battle_result AS BIGINT) IN (1, 2)
    GROUP BY 1
), distribution AS (
    SELECT m.metric_value, COUNT(*) AS role_count
    FROM cohort c
    LEFT JOIN metric m ON c."#account_id" = m."#account_id"
    GROUP BY 1
)
SELECT metric_value AS "最高通关关卡",
       SUM(role_count) OVER () AS "符合筛选条件角色数",
       role_count AS "分布角色数",
       ROUND(role_count * 1.0000 / NULLIF(SUM(role_count) OVER (), 0), 4) AS "人数占比"
FROM distribution
ORDER BY metric_value NULLS FIRST;
