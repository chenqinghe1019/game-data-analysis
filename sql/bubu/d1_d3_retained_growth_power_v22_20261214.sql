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
      AND e."$part_event" IN ('log_in_out', 'battle_log')
), metric AS (
    SELECT "#account_id", MAX_BY(TRY_CAST(power AS DOUBLE), "#event_time") AS metric_value
    FROM events
    WHERE "$part_event" IN ('log_in_out', 'battle_log') AND TRY_CAST(power AS DOUBLE) IS NOT NULL
    GROUP BY 1
), bins (group_id, group_label) AS (
    VALUES
        (1, '(0,7000]'),
        (2, '(7000,8000]'),
        (3, '(8000,9000]'),
        (4, '(9000,10000]'),
        (5, '(10000,11000]'),
        (6, '(11000,12000]'),
        (7, '(12000,13000]'),
        (8, '(13000,14000]'),
        (9, '(14000,15000]'),
        (10, '(15000,16000]'),
        (11, '(16000,17000]'),
        (12, '(17000,18000]'),
        (13, '(18000,19000]'),
        (14, '(19000,20000]'),
        (15, '(20000,22000]'),
        (16, '(22000,24000]'),
        (17, '(24000,26000]'),
        (18, '(26000,28000]'),
        (19, '(28000,30000]'),
        (20, '(30000,32000]'),
        (21, '(32000,34000]'),
        (22, '(34000,36000]'),
        (23, '(36000,38000]'),
        (24, '(38000,40000]'),
        (25, '(40000,42000]'),
        (26, '(42000,44000]'),
        (27, '(44000,46000]'),
        (28, '(46000,48000]'),
        (29, '(48000,50000]'),
        (30, '(50000,55000]'),
        (31, '(55000,60000]'),
        (32, '(60000,65000]'),
        (33, '(65000,70000]'),
        (34, '(70000,75000]'),
        (35, '(75000,80000]'),
        (36, '(80000,85000]'),
        (37, '(85000,90000]'),
        (38, '(90000,95000]'),
        (39, '(95000,100000]'),
        (40, '(100000,110000]'),
        (41, '(110000,120000]'),
        (42, '(120000,130000]'),
        (43, '(130000,140000]'),
        (44, '(140000,150000]'),
        (45, '(150000,160000]'),
        (46, '(160000,170000]'),
        (47, '(170000,180000]'),
        (48, '(180000,190000]'),
        (49, '(190000,200000]'),
        (50, '(200000,220000]'),
        (51, '(220000,240000]'),
        (52, '(240000,260000]'),
        (53, '(260000,280000]'),
        (54, '(280000,300000]'),
        (55, '(300000,320000]'),
        (56, '(320000,340000]'),
        (57, '(340000,360000]'),
        (58, '(360000,380000]'),
        (59, '(380000,400000]'),
        (60, '(400000,420000]'),
        (61, '(420000,440000]'),
        (62, '(440000,460000]'),
        (63, '(460000,480000]'),
        (64, '(480000,500000]'),
        (65, '(500000,550000]'),
        (66, '(550000,600000]'),
        (67, '(600000,650000]'),
        (68, '(650000,700000]'),
        (69, '(700000,750000]'),
        (70, '(750000,800000]'),
        (71, '(800000,850000]'),
        (72, '(850000,900000]'),
        (73, '(900000,950000]'),
        (74, '(950000,1000000]'),
        (75, '(1000000,1100000]'),
        (76, '(1100000,1200000]'),
        (77, '(1200000,1300000]'),
        (78, '(1300000,1400000]'),
        (79, '(1400000,1500000]'),
        (80, '(1500000,1600000]'),
        (81, '(1600000,1700000]'),
        (82, '(1700000,1800000]'),
        (83, '(1800000,1900000]'),
        (84, '(1900000,2000000]'),
        (85, '(2000000,2250000]'),
        (86, '(2250000,2500000]'),
        (87, '(2500000,2750000]'),
        (88, '(2750000,3000000]'),
        (89, '(3000000,3250000]'),
        (90, '(3250000,3500000]'),
        (91, '(3500000,3750000]'),
        (92, '(3750000,4000000]'),
        (93, '(4000000,4250000]'),
        (94, '(4250000,4500000]'),
        (95, '(4500000,4750000]'),
        (96, '(4750000,5000000]'),
        (97, '(5000000,6000000]'),
        (98, '(6000000,8000000]'),
        (99, '(8000000,10000000]'),
        (100, '(10000000,20000000]'),
        (101, '(20000000,50000000]'),
        (102, '>50000000'),
        (103, '无记录或非正值')
), classified AS (
    SELECT c."#account_id",
        CASE
            WHEN m.metric_value IS NULL OR m.metric_value <= 0 THEN 103
            WHEN m.metric_value <= 7000 THEN 1
            WHEN m.metric_value <= 8000 THEN 2
            WHEN m.metric_value <= 9000 THEN 3
            WHEN m.metric_value <= 10000 THEN 4
            WHEN m.metric_value <= 11000 THEN 5
            WHEN m.metric_value <= 12000 THEN 6
            WHEN m.metric_value <= 13000 THEN 7
            WHEN m.metric_value <= 14000 THEN 8
            WHEN m.metric_value <= 15000 THEN 9
            WHEN m.metric_value <= 16000 THEN 10
            WHEN m.metric_value <= 17000 THEN 11
            WHEN m.metric_value <= 18000 THEN 12
            WHEN m.metric_value <= 19000 THEN 13
            WHEN m.metric_value <= 20000 THEN 14
            WHEN m.metric_value <= 22000 THEN 15
            WHEN m.metric_value <= 24000 THEN 16
            WHEN m.metric_value <= 26000 THEN 17
            WHEN m.metric_value <= 28000 THEN 18
            WHEN m.metric_value <= 30000 THEN 19
            WHEN m.metric_value <= 32000 THEN 20
            WHEN m.metric_value <= 34000 THEN 21
            WHEN m.metric_value <= 36000 THEN 22
            WHEN m.metric_value <= 38000 THEN 23
            WHEN m.metric_value <= 40000 THEN 24
            WHEN m.metric_value <= 42000 THEN 25
            WHEN m.metric_value <= 44000 THEN 26
            WHEN m.metric_value <= 46000 THEN 27
            WHEN m.metric_value <= 48000 THEN 28
            WHEN m.metric_value <= 50000 THEN 29
            WHEN m.metric_value <= 55000 THEN 30
            WHEN m.metric_value <= 60000 THEN 31
            WHEN m.metric_value <= 65000 THEN 32
            WHEN m.metric_value <= 70000 THEN 33
            WHEN m.metric_value <= 75000 THEN 34
            WHEN m.metric_value <= 80000 THEN 35
            WHEN m.metric_value <= 85000 THEN 36
            WHEN m.metric_value <= 90000 THEN 37
            WHEN m.metric_value <= 95000 THEN 38
            WHEN m.metric_value <= 100000 THEN 39
            WHEN m.metric_value <= 110000 THEN 40
            WHEN m.metric_value <= 120000 THEN 41
            WHEN m.metric_value <= 130000 THEN 42
            WHEN m.metric_value <= 140000 THEN 43
            WHEN m.metric_value <= 150000 THEN 44
            WHEN m.metric_value <= 160000 THEN 45
            WHEN m.metric_value <= 170000 THEN 46
            WHEN m.metric_value <= 180000 THEN 47
            WHEN m.metric_value <= 190000 THEN 48
            WHEN m.metric_value <= 200000 THEN 49
            WHEN m.metric_value <= 220000 THEN 50
            WHEN m.metric_value <= 240000 THEN 51
            WHEN m.metric_value <= 260000 THEN 52
            WHEN m.metric_value <= 280000 THEN 53
            WHEN m.metric_value <= 300000 THEN 54
            WHEN m.metric_value <= 320000 THEN 55
            WHEN m.metric_value <= 340000 THEN 56
            WHEN m.metric_value <= 360000 THEN 57
            WHEN m.metric_value <= 380000 THEN 58
            WHEN m.metric_value <= 400000 THEN 59
            WHEN m.metric_value <= 420000 THEN 60
            WHEN m.metric_value <= 440000 THEN 61
            WHEN m.metric_value <= 460000 THEN 62
            WHEN m.metric_value <= 480000 THEN 63
            WHEN m.metric_value <= 500000 THEN 64
            WHEN m.metric_value <= 550000 THEN 65
            WHEN m.metric_value <= 600000 THEN 66
            WHEN m.metric_value <= 650000 THEN 67
            WHEN m.metric_value <= 700000 THEN 68
            WHEN m.metric_value <= 750000 THEN 69
            WHEN m.metric_value <= 800000 THEN 70
            WHEN m.metric_value <= 850000 THEN 71
            WHEN m.metric_value <= 900000 THEN 72
            WHEN m.metric_value <= 950000 THEN 73
            WHEN m.metric_value <= 1000000 THEN 74
            WHEN m.metric_value <= 1100000 THEN 75
            WHEN m.metric_value <= 1200000 THEN 76
            WHEN m.metric_value <= 1300000 THEN 77
            WHEN m.metric_value <= 1400000 THEN 78
            WHEN m.metric_value <= 1500000 THEN 79
            WHEN m.metric_value <= 1600000 THEN 80
            WHEN m.metric_value <= 1700000 THEN 81
            WHEN m.metric_value <= 1800000 THEN 82
            WHEN m.metric_value <= 1900000 THEN 83
            WHEN m.metric_value <= 2000000 THEN 84
            WHEN m.metric_value <= 2250000 THEN 85
            WHEN m.metric_value <= 2500000 THEN 86
            WHEN m.metric_value <= 2750000 THEN 87
            WHEN m.metric_value <= 3000000 THEN 88
            WHEN m.metric_value <= 3250000 THEN 89
            WHEN m.metric_value <= 3500000 THEN 90
            WHEN m.metric_value <= 3750000 THEN 91
            WHEN m.metric_value <= 4000000 THEN 92
            WHEN m.metric_value <= 4250000 THEN 93
            WHEN m.metric_value <= 4500000 THEN 94
            WHEN m.metric_value <= 4750000 THEN 95
            WHEN m.metric_value <= 5000000 THEN 96
            WHEN m.metric_value <= 6000000 THEN 97
            WHEN m.metric_value <= 8000000 THEN 98
            WHEN m.metric_value <= 10000000 THEN 99
            WHEN m.metric_value <= 20000000 THEN 100
            WHEN m.metric_value <= 50000000 THEN 101
            ELSE 102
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
