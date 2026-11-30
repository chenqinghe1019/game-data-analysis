WITH
params AS (
    SELECT DATE_ADD('day', -1, CAST(CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai' AS DATE)) AS complete_day
),
batches(batch, launch_day) AS (
    VALUES (1, DATE '2026-11-11'), (2, DATE '2026-11-16')
),
groups(group_id, batch, region_start, region_end) AS (
    VALUES (1, 1, 1, 45), (2, 1, 46, 121), (3, 1, 122, 133), (4, 1, 134, 146),
           (5, 2, 147, 299), (6, 2, 300, 432), (7, 2, 433, 559), (8, 2, 560, 825),
           (9, 2, 826, 1040)
),
comparison_groups(group_id, source_group_id, batch, region_start, region_end, skip_offset) AS (
    SELECT group_id, group_id, batch, region_start, region_end, CAST(NULL AS BIGINT)
    FROM groups
    UNION ALL
    SELECT 11, g.group_id, g.batch, g.region_start, g.region_end,
           DATE_DIFF('day', b.launch_day, DATE '2026-11-17')
    FROM groups g
    JOIN batches b ON b.batch = g.batch
    WHERE g.group_id = 9
),
anchors AS (
    SELECT g.*, b.launch_day, p.phase, DATE_ADD('day', p.offset_day, b.launch_day) AS anchor_day
    FROM comparison_groups g
    JOIN batches b ON b.batch = g.batch
    CROSS JOIN (VALUES ('前', -14), ('后', 0)) AS p(phase, offset_day)
),
activity AS (
    SELECT DISTINCT g.group_id, e."#user_id" AS uid, CAST(e."$part_date" AS DATE) AS stat_day
    FROM ta.v_event_41 e
    JOIN groups g ON TRY_CAST(e.region_id AS BIGINT) BETWEEN g.region_start AND g.region_end
    CROSS JOIN params p
    WHERE e."$part_date" BETWEEN '2026-10-28'
      AND CAST(LEAST(p.complete_day, DATE '2026-11-24') AS VARCHAR)
      AND e."$part_event" = 'in_out_log'
      AND e.domain = 'release'
      AND e."#user_id" IS NOT NULL
),
vip_history AS (
    SELECT e."#user_id" AS uid,
           MAX(GREATEST(
               COALESCE(TRY_CAST(e."before" AS INTEGER), 0),
               COALESCE(TRY_CAST(e."after" AS INTEGER), 0), 0
           )) FILTER (WHERE e."$part_date" < '2026-11-11') AS vip_first_batch,
           MAX(GREATEST(
               COALESCE(TRY_CAST(e."before" AS INTEGER), 0),
               COALESCE(TRY_CAST(e."after" AS INTEGER), 0), 0
           )) AS vip_second_batch
    FROM ta.v_event_41 e
    WHERE e."$part_date" <= '2026-11-15'
      AND e."$part_event" = 'vip_change_log'
      AND e.domain = 'release'
      AND e."#user_id" IS NOT NULL
    GROUP BY 1
),
cohort AS (
    SELECT
        a.group_id, a.source_group_id, a.phase, a.anchor_day, a.skip_offset, d.uid,
        COALESCE(CASE WHEN a.batch = 1 THEN v.vip_first_batch ELSE v.vip_second_batch END, 0) AS vip
    FROM anchors a
    JOIN activity d ON d.group_id = a.source_group_id AND d.stat_day = a.anchor_day
    LEFT JOIN vip_history v ON v.uid = d.uid
),
first_return AS (
    SELECT c.group_id, c.phase, c.anchor_day, c.skip_offset, c.uid, c.vip,
           MIN(DATE_DIFF('day', c.anchor_day, d.stat_day)
               - CASE WHEN d.stat_day > DATE_ADD('day', c.skip_offset, c.anchor_day) THEN 1 ELSE 0 END
           ) AS return_day
    FROM cohort c
    LEFT JOIN activity d
      ON d.group_id = c.source_group_id
     AND d.uid = c.uid
     AND d.stat_day BETWEEN DATE_ADD('day', 1, c.anchor_day)
                       AND DATE_ADD('day', IF(c.skip_offset IS NULL, 7, 8), c.anchor_day)
     AND (c.skip_offset IS NULL OR d.stat_day <> DATE_ADD('day', c.skip_offset, c.anchor_day))
    GROUP BY 1, 2, 3, 4, 5, 6
),
counts AS (
    SELECT r.group_id, r.phase, r.vip, h.n, COUNT(*) AS users,
           IF(
               DATE_ADD('day', h.n + IF(r.skip_offset <= h.n, 1, 0), r.anchor_day) <= p.complete_day,
               COUNT_IF(r.return_day BETWEEN 1 AND h.n),
               NULL
           ) AS returned
    FROM first_return r
    CROSS JOIN params p
    CROSS JOIN (VALUES (1), (3), (7)) AS h(n)
    GROUP BY GROUPING SETS (
        (r.group_id, r.phase, r.anchor_day, r.skip_offset, p.complete_day, h.n, r.vip),
        (r.group_id, r.phase, r.anchor_day, r.skip_offset, p.complete_day, h.n)
    )
),
paired AS (
    SELECT group_id, vip, n,
           MAX(users) FILTER (WHERE phase = '前') AS before_users,
           MAX(users) FILTER (WHERE phase = '后') AS after_users,
           MAX(returned) FILTER (WHERE phase = '前') AS before_returned,
           MAX(returned) FILTER (WHERE phase = '后') AS after_returned
    FROM counts
    GROUP BY 1, 2, 3
),
display AS (
    SELECT group_id, vip, n, before_users, after_users,
           CONCAT(
               CASE
                   WHEN before_users IS NULL THEN '缺样本'
                   WHEN before_returned IS NULL THEN '待观察'
                   ELSE FORMAT('%d人（%.1f%%）', before_returned, 100.0 * before_returned / before_users)
               END,
               ' → ',
               CASE
                   WHEN after_users IS NULL THEN '缺样本'
                   WHEN after_returned IS NULL THEN '待观察'
                   ELSE FORMAT('%d人（%.1f%%）', after_returned, 100.0 * after_returned / after_users)
               END
           ) AS return_text
    FROM paired
)
SELECT
    g.batch AS "批次",
    g.group_id AS "合服组",
    CONCAT(CAST(g.region_start AS VARCHAR), '-', CAST(g.region_end AS VARCHAR)) AS "合服区服范围",
    IF(g.skip_offset IS NULL, '自然日', '剔除关服日') AS "对比口径",
    IF(d.vip IS NULL, '全量', CONCAT('V', CAST(d.vip AS VARCHAR))) AS "进入SLG前历史最高VIP",
    MAX(d.before_users) AS "上线前活跃样本数",
    MAX(d.after_users) AS "上线后活跃样本数",
    MAX(d.return_text) FILTER (WHERE d.n = 1) AS "首个观测日回访人数与回访率（前 → 后）",
    MAX(d.return_text) FILTER (WHERE d.n = 3) AS "前3个观测日累计回访人数与回访率（前 → 后）",
    MAX(d.return_text) FILTER (WHERE d.n = 7) AS "前7个观测日累计回访人数与回访率（前 → 后）"
FROM comparison_groups g
JOIN display d ON d.group_id = g.group_id
GROUP BY g.batch, g.group_id, g.region_start, g.region_end, g.skip_offset, d.vip
ORDER BY g.batch, g.group_id, d.vip NULLS FIRST