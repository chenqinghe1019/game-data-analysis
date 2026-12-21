-- 细化 3（肉鸽放回关卡维度）：下方了（26.11.23-12.03）清洗后有效角色，前 14 天
-- 基于 t_s_skill_rouge 编码规则（前4位=所属英雄ID，第5位3=6级大招）关联 ta_ext.heroid_41
-- 按 5 个主线关卡段输出肉鸽点选 Top10 英雄的点选占比、触及局数、6级大招局数与大招占比

WITH
xf_raw_cohort AS (
    SELECT "#account_id" AS account_id, MIN(DATE(create_role_time)) AS create_date
    FROM ta.v_user_41
    WHERE domain = 'release' AND "#account_id" IS NOT NULL AND create_role_time IS NOT NULL
    GROUP BY "#account_id"
    HAVING MIN(DATE(create_role_time)) BETWEEN DATE '2026-11-23' AND DATE '2026-12-03'
),
xf_clean_cohort AS (
    SELECT c.account_id, c.create_date
    FROM xf_raw_cohort c
    INNER JOIN (
        SELECT e."#account_id" AS account_id,
               MAX(CASE WHEN DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 = 1 AND TRY_CAST(e.map_id AS BIGINT) = 3 THEN 1 ELSE 0 END) AS pass_1_3_d1,
               COUNT(DISTINCT CASE WHEN DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 BETWEEN 2 AND 7 THEN TRY_CAST(e.map_id AS BIGINT) END) AS d2_d7_pass
        FROM ta.v_event_41 e INNER JOIN xf_raw_cohort r ON e."#account_id" = r.account_id
        WHERE e."$part_event" = 'battle_result' AND e.domain = 'release'
          AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-09'
          AND TRY_CAST(e.battle_type AS BIGINT) = 1 AND TRY_CAST(e.battle_result AS DOUBLE) IN (1.0, 2.0)
          AND DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 7
        GROUP BY 1
    ) b ON c.account_id = b.account_id AND b.pass_1_3_d1 = 1
    LEFT JOIN (
        SELECT e."#account_id" AS account_id,
               MAX(CASE WHEN DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 = 2 THEN 1 ELSE 0 END) AS d2_l,
               MAX(CASE WHEN DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 = 7 THEN 1 ELSE 0 END) AS d7_l
        FROM ta.v_event_41 e INNER JOIN xf_raw_cohort r ON e."#account_id" = r.account_id
        WHERE e."$part_event" = 'in_out_log' AND e.domain = 'release'
          AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-09'
          AND DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 IN (2, 7)
        GROUP BY 1
    ) a ON c.account_id = a.account_id
    LEFT JOIN (
        SELECT e."#account_id" AS account_id, SUM(COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0) AS d1_d7_pay
        FROM ta.v_event_41 e INNER JOIN xf_raw_cohort r ON e."#account_id" = r.account_id
        WHERE e."$part_event" = 'pay_log' AND e.domain = 'release'
          AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-09'
          AND COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0
          AND DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 7
        GROUP BY 1
    ) p ON c.account_id = p.account_id
    WHERE NOT (COALESCE(a.d2_l, 0) = 1 AND COALESCE(a.d7_l, 0) = 1 AND b.d2_d7_pass <= 3 AND COALESCE(p.d1_d7_pay, 0.0) = 0.0)
),
xf_hero_dim AS (
    SELECT TRY_CAST(heroid AS BIGINT) AS heroid, MAX(TRIM(CAST(heroname AS VARCHAR))) AS heroname
    FROM ta_ext.heroid_41 GROUP BY 1
),
rogue_unnest AS (
    SELECT
        CASE
            WHEN TRY_CAST(e.map_id AS BIGINT) BETWEEN 3 AND 5 THEN '1_03-05关(1-3~2-2)'
            WHEN TRY_CAST(e.map_id AS BIGINT) BETWEEN 6 AND 10 THEN '2_06-10关(2-3~4-1)'
            WHEN TRY_CAST(e.map_id AS BIGINT) BETWEEN 11 AND 15 THEN '3_11-15关(4-2~5-3)'
            WHEN TRY_CAST(e.map_id AS BIGINT) BETWEEN 16 AND 20 THEN '4_16-20关(6-1~7-2)'
            WHEN TRY_CAST(e.map_id AS BIGINT) BETWEEN 21 AND 30 THEN '5_21-30关(7-3~10-3)'
        END AS stage_band,
        CONCAT(e."#account_id", '_', CAST(e.battle_uid AS VARCHAR)) AS uniq_battle,
        TRY_CAST(SUBSTR(TRIM(sk), 1, 4) AS BIGINT) AS hero_id,
        SUBSTR(TRIM(sk), 5, 1) AS skill_tier
    FROM ta.v_event_41 e
    INNER JOIN xf_clean_cohort c ON e."#account_id" = c.account_id
    CROSS JOIN UNNEST(e.skill_chosen) AS t(sk)
    WHERE e."$part_event" = 'rougue_skill' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-16'
      AND TRY_CAST(e.battle_type AS BIGINT) = 1 AND TRY_CAST(e.map_id AS BIGINT) BETWEEN 3 AND 30
      AND e.battle_uid IS NOT NULL AND e.skill_chosen IS NOT NULL AND LENGTH(TRIM(sk)) = 8
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
),
stage_totals AS (
    SELECT stage_band, COUNT(*) AS band_total_picks, COUNT(DISTINCT uniq_battle) AS band_total_battles
    FROM rogue_unnest GROUP BY 1
),
hero_stage_agg AS (
    SELECT
        r.stage_band,
        COALESCE(h.heroname, CAST(r.hero_id AS VARCHAR)) AS hero_name,
        COUNT(*) AS pick_cnt,
        COUNT(DISTINCT r.uniq_battle) AS hero_battles,
        COUNT(DISTINCT CASE WHEN r.skill_tier = '3' THEN r.uniq_battle END) AS ult_battles,
        ROW_NUMBER() OVER (PARTITION BY r.stage_band ORDER BY COUNT(*) DESC) AS rn
    FROM rogue_unnest r
    LEFT JOIN xf_hero_dim h ON r.hero_id = h.heroid
    GROUP BY 1, 2
)
SELECT
    a.stage_band AS "关卡段",
    a.rn AS "排名",
    a.hero_name AS "所属英雄",
    a.pick_cnt AS "肉鸽点选次数",
    ROUND(a.pick_cnt * 1.0000 / NULLIF(t.band_total_picks, 0), 4) AS "肉鸽点选占比",
    a.hero_battles AS "触及局数",
    ROUND(a.hero_battles * 1.0000 / NULLIF(t.band_total_battles, 0), 4) AS "局内出现率",
    a.ult_battles AS "6级大招局数",
    ROUND(a.ult_battles * 1.0000 / NULLIF(a.hero_battles, 0), 4) AS "大招解锁转化率"
FROM hero_stage_agg a
INNER JOIN stage_totals t ON a.stage_band = t.stage_band
WHERE a.rn <= 10
ORDER BY "关卡段" ASC, "排名" ASC
