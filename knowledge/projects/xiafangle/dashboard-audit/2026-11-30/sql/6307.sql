WITH
settings AS (
    SELECT DATE '2026-11-16' AS launch_day,
           DATE '2026-11-17' AS closure_day,
           DATE_ADD('day', -1, CAST(CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai' AS DATE)) AS complete_day
),
window_size AS (
    SELECT *, LEAST(7, GREATEST(0, DATE_DIFF('day', launch_day, complete_day) + 1)) AS window_days
    FROM settings
),
day_modes(day_mode, skip_closure) AS (
    VALUES (1, false), (2, true)
),
pay_modes(pay_mode) AS (
    VALUES (1), (2), (3)
),
compare_days AS (
    SELECT d.day_mode, s.phase,
           DATE_ADD('day', i - IF(s.phase = '前', w.window_days, 0), w.launch_day) AS stat_day
    FROM window_size w
    CROSS JOIN day_modes d
    CROSS JOIN (VALUES ('前'), ('后')) AS s(phase)
    CROSS JOIN UNNEST(SEQUENCE(0, 6)) AS t(i)
    WHERE i < w.window_days
      -- 上线前后一并跳过关服日所在的窗口位置。
      AND (NOT d.skip_closure OR i <> DATE_DIFF('day', w.launch_day, w.closure_day))
),
date_window AS (
    SELECT day_mode, phase, COUNT(*) AS days,
           ARRAY_JOIN(ARRAY_AGG(CAST(stat_day AS VARCHAR) ORDER BY stat_day), '、') AS dates
    FROM compare_days
    GROUP BY 1, 2
),
product_flags AS (
    SELECT TRY_CAST(product_id AS BIGINT) AS product_id,
           CAST(product_name AS VARCHAR) AS product_name,
           MAX(IF(TRIM(CAST(product_type_two AS VARCHAR)) = '赛季英雄雅典娜', 1, 0)) AS athena,
           MAX(IF(TRIM(CAST(product_type_two AS VARCHAR)) = 'SLG礼包', 1, 0)) AS slg_gift,
           MAX(IF(TRIM(CAST(product_type_two AS VARCHAR)) <> 'SLG礼包', 1, 0)) AS excluded
    FROM ta_ext.product_id_name_41
    WHERE TRIM(CAST(product_type_two AS VARCHAR)) IN (
        '赛季英雄雅典娜', '萱萱升星', '天魔法印', '限时双战令',
        'S2赛季礼包', '天师驱诡', 'S2赛季战令', '萱萱补星包', '闹诡金矿', 'SLG礼包'
    )
      AND product_id IS NOT NULL
      AND product_name IS NOT NULL
    GROUP BY 1, 2
),
events AS (
    SELECT CAST(e."$part_date" AS DATE) AS stat_day, e."#user_id" AS uid,
           e."$part_event" = 'in_out_log' AS active,
           CASE WHEN e."$part_event" = 'pay_log' THEN
                COALESCE(NULLIF(TRY_CAST(e.payment AS DOUBLE), 0),
                         TRY_CAST(e.token_payment AS DOUBLE), 0) / 100.0
                ELSE 0.0 END AS amount,
           COALESCE(a.athena, 0) = 1 AS is_athena,
           COALESCE(a.excluded, 0) = 1 AS is_excluded,
           COALESCE(a.slg_gift, 0) = 1 AS is_slg_gift
    FROM ta.v_event_41 e
    LEFT JOIN product_flags a
      ON e."$part_event" = 'pay_log'
     AND TRY_CAST(e.product_id AS BIGINT) = a.product_id
     AND CAST(e.product_name AS VARCHAR) = a.product_name
    CROSS JOIN settings s
    WHERE e.domain = 'release'
      AND TRY_CAST(e.region_id AS BIGINT) BETWEEN 826 AND 1040
      AND e."#user_id" IS NOT NULL
      AND e."$part_event" IN ('in_out_log', 'pay_log')
      AND e."$part_date" BETWEEN '2026-11-09'
          AND CAST(LEAST(s.complete_day, DATE '2026-11-22') AS VARCHAR)
),
player_day AS (
    SELECT stat_day, uid, MAX(IF(active, 1, 0)) AS active,
           SUM(amount) AS revenue,
           SUM(IF(is_athena, amount, 0.0)) AS athena,
           SUM(IF(is_excluded, amount, 0.0)) AS excluded_revenue,
           SUM(IF(is_athena, 0.0, amount)) AS revenue_without_athena,
           SUM(IF(is_excluded, 0.0, amount)) AS revenue_without_nine,
           SUM(IF(is_slg_gift AND amount > 0, amount, 0.0)) AS slg_gifts,
           SUM(IF(is_slg_gift AND NOT is_athena AND amount > 0, amount, 0.0)) AS gifts_without_athena,
           SUM(IF(is_slg_gift AND NOT is_excluded AND amount > 0, amount, 0.0)) AS gifts_without_nine
    FROM events
    GROUP BY 1, 2
),
pay_view AS (
    SELECT u.*, p.pay_mode,
           CASE p.pay_mode
               WHEN 1 THEN u.revenue
               WHEN 2 THEN u.revenue_without_athena
               WHEN 3 THEN u.revenue_without_nine
           END AS selected_revenue,
           CASE p.pay_mode
               WHEN 1 THEN u.slg_gifts
               WHEN 2 THEN u.gifts_without_athena
               WHEN 3 THEN u.gifts_without_nine
           END AS selected_gifts
    FROM player_day u
    CROSS JOIN pay_modes p
),
period_totals AS (
    SELECT c.day_mode, p.pay_mode, c.phase,
           COUNT(DISTINCT CASE WHEN u.active = 1 THEN u.uid END) AS active_users,
           COUNT_IF(u.active = 1) AS active_user_days,
           COUNT(DISTINCT CASE WHEN u.selected_revenue > 0 THEN u.uid END) AS pay_users,
           COALESCE(SUM(u.selected_revenue), 0.0) AS revenue,
           COALESCE(SUM(u.selected_gifts), 0.0) AS slg_gifts,
           COALESCE(SUM(u.athena), 0.0) AS athena,
           COALESCE(SUM(u.excluded_revenue), 0.0) AS excluded_revenue
    FROM compare_days c
    CROSS JOIN pay_modes p
    LEFT JOIN pay_view u ON u.stat_day = c.stat_day AND u.pay_mode = p.pay_mode
    GROUP BY 1, 2, 3
)
SELECT
    '826–1040' AS "区服",
    IF(b.day_mode=1,'含关服日','剔除关服日') AS "日期口径",
    CASE b.pay_mode
        WHEN 1 THEN '全部付费'
        WHEN 2 THEN '仅剔除赛季英雄雅典娜'
        WHEN 3 THEN '剔除指定9个付费小类'
    END AS "付费口径",
    bd.days AS "前后各观察天数",
    bd.dates AS "上线前日期",
    ad.dates AS "上线后日期",
    ROUND(b.revenue,2) AS "上线前流水（元）",
    ROUND(a.revenue,2) AS "上线后流水（元）",
    ROUND(a.revenue-b.revenue,2) AS "流水变化额（元）",
    ROUND(a.revenue/NULLIF(b.revenue,0)-1,4) AS "流水变化率",
    ROUND(b.slg_gifts,2) AS "上线前SLG礼包流水（元）",
    ROUND(a.slg_gifts,2) AS "上线后SLG礼包流水（元）",
    ROUND(b.slg_gifts/NULLIF(b.revenue,0),4) AS "上线前SLG礼包流水占比",
    ROUND(a.slg_gifts/NULLIF(a.revenue,0),4) AS "上线后SLG礼包流水占比",
    ROUND(b.revenue/bd.days,2) AS "上线前日均流水（元）",
    ROUND(a.revenue/ad.days,2) AS "上线后日均流水（元）",
    ROUND(b.athena,2) AS "上线前雅典娜流水（元）",
    ROUND(a.athena,2) AS "上线后雅典娜流水（元）",
    ROUND(b.excluded_revenue,2) AS "上线前9个小类流水（元）",
    ROUND(a.excluded_revenue,2) AS "上线后9个小类流水（元）",
    ROUND(CAST(b.active_user_days AS DOUBLE)/bd.days,2) AS "上线前日均活跃",
    ROUND(CAST(a.active_user_days AS DOUBLE)/ad.days,2) AS "上线后日均活跃",
    b.pay_users AS "上线前付费人数",
    a.pay_users AS "上线后付费人数",
    ROUND(CAST(b.pay_users AS DOUBLE)/NULLIF(b.active_users,0),4) AS "上线前付费率",
    ROUND(CAST(a.pay_users AS DOUBLE)/NULLIF(a.active_users,0),4) AS "上线后付费率"
FROM period_totals b
JOIN period_totals a ON a.day_mode=b.day_mode AND a.pay_mode=b.pay_mode AND a.phase='后'
JOIN date_window bd ON bd.day_mode=b.day_mode AND bd.phase='前'
JOIN date_window ad ON ad.day_mode=a.day_mode AND ad.phase='后'
WHERE b.phase='前'
ORDER BY b.day_mode,b.pay_mode