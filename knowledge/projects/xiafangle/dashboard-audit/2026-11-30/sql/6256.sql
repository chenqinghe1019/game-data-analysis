WITH
params AS (SELECT DATE_ADD('day', -1, CAST(CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai' AS DATE)) AS complete_day),
batches(batch, first_region, last_region, launch_day) AS (
    VALUES (1, 1, 146, DATE '2026-11-11'),
           (2, 147, 1040, DATE '2026-11-16')
),
anchors AS (
    SELECT b.batch, p.phase, DATE_ADD('day', p.offset_day, b.launch_day) AS anchor_day
    FROM batches b
    CROSS JOIN (VALUES ('前', -14), ('后', 0)) AS p(phase, offset_day)
),
activity AS (
    SELECT DISTINCT b.batch, e."#user_id" AS uid, CAST(e."$part_date" AS DATE) AS day
    FROM ta.v_event_41 e
    JOIN batches b ON TRY_CAST(e.region_id AS BIGINT) BETWEEN b.first_region AND b.last_region
    CROSS JOIN params p
    WHERE e."$part_date" BETWEEN '2026-10-28' AND CAST(p.complete_day AS VARCHAR)
      AND e."$part_event" = 'in_out_log' AND e.domain = 'release' AND e."#user_id" IS NOT NULL
),
vip_events AS (
    SELECT e."#user_id" AS uid, CAST(e."$part_date" AS DATE) AS day,
           e."#event_time" AS event_time,
           TRY_CAST(e."before" AS INTEGER) AS vip_before,
           TRY_CAST(e."after" AS INTEGER) AS vip_after
    FROM ta.v_event_41 e
    CROSS JOIN params p
    WHERE e."$part_date" <= CAST(p.complete_day AS VARCHAR)
      AND e."$part_event" = 'vip_change_log' AND e.domain = 'release'
      AND e."#user_id" IS NOT NULL
),
cohort AS (
    SELECT a.batch, a.phase, a.anchor_day, d.uid,
           COALESCE(CONCAT('V', CAST(COALESCE(
               MAX_BY(v.vip_after, v.event_time) FILTER (WHERE v.day < a.anchor_day AND v.vip_after >= 0),
               MIN_BY(v.vip_before, v.event_time) FILTER (WHERE v.day >= a.anchor_day AND v.vip_before >= 0)
           ) AS VARCHAR)), 'VIP未知') AS pay_band
    FROM anchors a
    JOIN activity d ON d.batch = a.batch AND d.day = a.anchor_day
    LEFT JOIN vip_events v ON v.uid = d.uid
    GROUP BY 1, 2, 3, 4
),
first_return AS (
    SELECT c.batch, c.phase, c.anchor_day, c.uid, c.pay_band,
           MIN(DATE_DIFF('day', c.anchor_day, d.day)) AS return_day
    FROM cohort c
    LEFT JOIN activity d ON d.batch = c.batch AND d.uid = c.uid
                       AND d.day BETWEEN DATE_ADD('day', 1, c.anchor_day) AND DATE_ADD('day', 7, c.anchor_day)
    GROUP BY 1, 2, 3, 4, 5
),
rates AS (
    SELECT r.batch, r.phase, COALESCE(r.pay_band, '全量') AS pay_band, h.n,
           COUNT(*) AS users,
           IF(DATE_ADD('day', h.n, r.anchor_day) <= p.complete_day,
              100.0 * CAST(COUNT_IF(r.return_day BETWEEN 1 AND h.n) AS DOUBLE) / COUNT(*), NULL) AS rate
    FROM first_return r
    CROSS JOIN params p
    CROSS JOIN (VALUES (1), (3), (7)) AS h(n)
    GROUP BY GROUPING SETS (
        (r.batch, r.phase, r.anchor_day, p.complete_day, h.n, r.pay_band),
        (r.batch, r.phase, r.anchor_day, p.complete_day, h.n)
    )
),
paired AS (
    SELECT batch, pay_band, n,
           MAX(users) FILTER (WHERE phase = '前') AS before_users,
           MAX(users) FILTER (WHERE phase = '后') AS after_users,
           MAX(rate) FILTER (WHERE phase = '前') AS before_rate,
           MAX(rate) FILTER (WHERE phase = '后') AS after_rate
    FROM rates
    GROUP BY 1, 2, 3
),
display AS (
    SELECT *, CASE
        WHEN before_users IS NULL OR after_users IS NULL THEN '缺样本'
        WHEN before_rate IS NULL OR after_rate IS NULL THEN '待观察'
        WHEN before_rate = 0 THEN FORMAT('0.0%% → %.1f%%', after_rate)
        ELSE FORMAT('%.1f%% → %.1f%%（%+.1f%%）', before_rate, after_rate,
                    100.0 * (after_rate / NULLIF(before_rate, 0) - 1))
    END AS rate_text
    FROM paired
)
SELECT batch AS "批次", pay_band AS "基准日VIP等级",
       MAX(before_users) AS "上线前样本", MAX(after_users) AS "上线后样本",
       MAX(rate_text) FILTER (WHERE n = 1) AS "D1回访率",
       MAX(rate_text) FILTER (WHERE n = 3) AS "D3回访率",
       MAX(rate_text) FILTER (WHERE n = 7) AS "D7回访率"
FROM display
GROUP BY 1, 2
ORDER BY batch, CASE WHEN pay_band = '全量' THEN 0 ELSE 1 END, TRY_CAST(SUBSTR(pay_band, 2) AS INTEGER) NULLS LAST, pay_band