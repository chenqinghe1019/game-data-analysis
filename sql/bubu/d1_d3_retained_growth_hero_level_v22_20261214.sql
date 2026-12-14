-- 一步两步 v22；6-7月新增；创角日及后两自然日，每角色仅一条指标。
-- 分母为前三天通关1-3且D7留存且D3-D7首次通关至少4关的新增角色（创角日为D1，创角后第6个自然日活跃）；无记录或非正值单独分组；不分月份、天数；按固定区间统计。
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
      AND e."$part_event" IN ('battle_log')
), metric AS (
    SELECT "#account_id", MAX_BY(REDUCE( REGEXP_EXTRACT_ALL(heroobject, '"Level"\s*:\s*([0-9]+)', 1), CAST(0 AS DOUBLE), (s, x) -> s + CAST(x AS DOUBLE), s -> s) / NULLIF(CARDINALITY(REGEXP_EXTRACT_ALL(heroobject, '"Level"\s*:\s*([0-9]+)', 1)), 0), "#event_time") AS metric_value
    FROM events
    WHERE "$part_event" = 'battle_log' AND CAST(battle_type AS VARCHAR) IN ('1', 'BattleSection') AND REGEXP_LIKE(heroobject, '"Level"\s*:\s*[0-9]+')
    GROUP BY 1
), bins (group_id, group_label) AS (
    VALUES
        (1, '(0,1]'),
        (2, '(1,2]'),
        (3, '(2,3]'),
        (4, '(3,4]'),
        (5, '(4,5]'),
        (6, '(5,6]'),
        (7, '(6,7]'),
        (8, '(7,8]'),
        (9, '(8,9]'),
        (10, '(9,10]'),
        (11, '(10,11]'),
        (12, '(11,12]'),
        (13, '(12,13]'),
        (14, '(13,14]'),
        (15, '(14,15]'),
        (16, '(15,16]'),
        (17, '(16,17]'),
        (18, '(17,18]'),
        (19, '(18,19]'),
        (20, '(19,20]'),
        (21, '(20,21]'),
        (22, '(21,22]'),
        (23, '(22,23]'),
        (24, '(23,24]'),
        (25, '(24,25]'),
        (26, '(25,26]'),
        (27, '(26,27]'),
        (28, '(27,28]'),
        (29, '(28,29]'),
        (30, '(29,30]'),
        (31, '(30,32]'),
        (32, '(32,34]'),
        (33, '(34,36]'),
        (34, '(36,38]'),
        (35, '(38,40]'),
        (36, '(40,42]'),
        (37, '(42,44]'),
        (38, '(44,46]'),
        (39, '(46,48]'),
        (40, '(48,50]'),
        (41, '(50,52]'),
        (42, '(52,54]'),
        (43, '(54,56]'),
        (44, '(56,58]'),
        (45, '(58,60]'),
        (46, '(60,65]'),
        (47, '(65,70]'),
        (48, '(70,75]'),
        (49, '(75,80]'),
        (50, '(80,85]'),
        (51, '(85,90]'),
        (52, '(90,95]'),
        (53, '(95,100]'),
        (54, '(100,105]'),
        (55, '(105,110]'),
        (56, '(110,115]'),
        (57, '(115,120]'),
        (58, '(120,125]'),
        (59, '(125,130]'),
        (60, '(130,135]'),
        (61, '(135,140]'),
        (62, '(140,145]'),
        (63, '(145,150]'),
        (64, '(150,160]'),
        (65, '(160,170]'),
        (66, '(170,180]'),
        (67, '(180,190]'),
        (68, '(190,200]'),
        (69, '(200,210]'),
        (70, '(210,220]'),
        (71, '(220,230]'),
        (72, '(230,240]'),
        (73, '(240,250]'),
        (74, '(250,260]'),
        (75, '(260,270]'),
        (76, '(270,280]'),
        (77, '(280,290]'),
        (78, '(290,300]'),
        (79, '(300,320]'),
        (80, '(320,340]'),
        (81, '(340,360]'),
        (82, '(360,380]'),
        (83, '(380,400]'),
        (84, '(400,420]'),
        (85, '(420,440]'),
        (86, '(440,460]'),
        (87, '(460,480]'),
        (88, '(480,500]'),
        (89, '(500,550]'),
        (90, '(550,600]'),
        (91, '(600,700]'),
        (92, '(700,800]'),
        (93, '(800,1000]'),
        (94, '>1000'),
        (95, '无记录或非正值')
), classified AS (
    SELECT c."#account_id",
        CASE
            WHEN m.metric_value IS NULL OR m.metric_value <= 0 THEN 95
            WHEN m.metric_value <= 1 THEN 1
            WHEN m.metric_value <= 2 THEN 2
            WHEN m.metric_value <= 3 THEN 3
            WHEN m.metric_value <= 4 THEN 4
            WHEN m.metric_value <= 5 THEN 5
            WHEN m.metric_value <= 6 THEN 6
            WHEN m.metric_value <= 7 THEN 7
            WHEN m.metric_value <= 8 THEN 8
            WHEN m.metric_value <= 9 THEN 9
            WHEN m.metric_value <= 10 THEN 10
            WHEN m.metric_value <= 11 THEN 11
            WHEN m.metric_value <= 12 THEN 12
            WHEN m.metric_value <= 13 THEN 13
            WHEN m.metric_value <= 14 THEN 14
            WHEN m.metric_value <= 15 THEN 15
            WHEN m.metric_value <= 16 THEN 16
            WHEN m.metric_value <= 17 THEN 17
            WHEN m.metric_value <= 18 THEN 18
            WHEN m.metric_value <= 19 THEN 19
            WHEN m.metric_value <= 20 THEN 20
            WHEN m.metric_value <= 21 THEN 21
            WHEN m.metric_value <= 22 THEN 22
            WHEN m.metric_value <= 23 THEN 23
            WHEN m.metric_value <= 24 THEN 24
            WHEN m.metric_value <= 25 THEN 25
            WHEN m.metric_value <= 26 THEN 26
            WHEN m.metric_value <= 27 THEN 27
            WHEN m.metric_value <= 28 THEN 28
            WHEN m.metric_value <= 29 THEN 29
            WHEN m.metric_value <= 30 THEN 30
            WHEN m.metric_value <= 32 THEN 31
            WHEN m.metric_value <= 34 THEN 32
            WHEN m.metric_value <= 36 THEN 33
            WHEN m.metric_value <= 38 THEN 34
            WHEN m.metric_value <= 40 THEN 35
            WHEN m.metric_value <= 42 THEN 36
            WHEN m.metric_value <= 44 THEN 37
            WHEN m.metric_value <= 46 THEN 38
            WHEN m.metric_value <= 48 THEN 39
            WHEN m.metric_value <= 50 THEN 40
            WHEN m.metric_value <= 52 THEN 41
            WHEN m.metric_value <= 54 THEN 42
            WHEN m.metric_value <= 56 THEN 43
            WHEN m.metric_value <= 58 THEN 44
            WHEN m.metric_value <= 60 THEN 45
            WHEN m.metric_value <= 65 THEN 46
            WHEN m.metric_value <= 70 THEN 47
            WHEN m.metric_value <= 75 THEN 48
            WHEN m.metric_value <= 80 THEN 49
            WHEN m.metric_value <= 85 THEN 50
            WHEN m.metric_value <= 90 THEN 51
            WHEN m.metric_value <= 95 THEN 52
            WHEN m.metric_value <= 100 THEN 53
            WHEN m.metric_value <= 105 THEN 54
            WHEN m.metric_value <= 110 THEN 55
            WHEN m.metric_value <= 115 THEN 56
            WHEN m.metric_value <= 120 THEN 57
            WHEN m.metric_value <= 125 THEN 58
            WHEN m.metric_value <= 130 THEN 59
            WHEN m.metric_value <= 135 THEN 60
            WHEN m.metric_value <= 140 THEN 61
            WHEN m.metric_value <= 145 THEN 62
            WHEN m.metric_value <= 150 THEN 63
            WHEN m.metric_value <= 160 THEN 64
            WHEN m.metric_value <= 170 THEN 65
            WHEN m.metric_value <= 180 THEN 66
            WHEN m.metric_value <= 190 THEN 67
            WHEN m.metric_value <= 200 THEN 68
            WHEN m.metric_value <= 210 THEN 69
            WHEN m.metric_value <= 220 THEN 70
            WHEN m.metric_value <= 230 THEN 71
            WHEN m.metric_value <= 240 THEN 72
            WHEN m.metric_value <= 250 THEN 73
            WHEN m.metric_value <= 260 THEN 74
            WHEN m.metric_value <= 270 THEN 75
            WHEN m.metric_value <= 280 THEN 76
            WHEN m.metric_value <= 290 THEN 77
            WHEN m.metric_value <= 300 THEN 78
            WHEN m.metric_value <= 320 THEN 79
            WHEN m.metric_value <= 340 THEN 80
            WHEN m.metric_value <= 360 THEN 81
            WHEN m.metric_value <= 380 THEN 82
            WHEN m.metric_value <= 400 THEN 83
            WHEN m.metric_value <= 420 THEN 84
            WHEN m.metric_value <= 440 THEN 85
            WHEN m.metric_value <= 460 THEN 86
            WHEN m.metric_value <= 480 THEN 87
            WHEN m.metric_value <= 500 THEN 88
            WHEN m.metric_value <= 550 THEN 89
            WHEN m.metric_value <= 600 THEN 90
            WHEN m.metric_value <= 700 THEN 91
            WHEN m.metric_value <= 800 THEN 92
            WHEN m.metric_value <= 1000 THEN 93
            ELSE 94
        END AS group_id
    FROM cohort c
    LEFT JOIN metric m ON c."#account_id" = m."#account_id"
), distribution AS (
    SELECT b.group_id, b.group_label, COUNT(c."#account_id") AS role_count
    FROM bins b
    LEFT JOIN classified c ON b.group_id = c.group_id
    GROUP BY 1, 2
)
SELECT group_id AS "组号", group_label AS "分布区间",
       SUM(role_count) OVER () AS "符合筛选条件角色数",
       role_count AS "分布角色数",
       ROUND(role_count * 1.0000 / NULLIF(SUM(role_count) OVER (), 0), 4) AS "人数占比"
FROM distribution
ORDER BY group_id;
