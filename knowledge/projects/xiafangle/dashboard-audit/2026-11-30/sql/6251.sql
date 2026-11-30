
WITH
-- 1. SLG开放批次
slg_batches AS (
    SELECT *
    FROM (
        VALUES
            (1, 1, 146, DATE '2026-11-11'),
            (2, 147, 1040, DATE '2026-11-16')
    ) AS t(batch_id, region_start, region_end, slg_date)
),

-- 2. 实际观察窗口：SLG进入当天起14天
batch_window AS (
    SELECT
        *,
        LEAST(
            14,
            GREATEST(
                0,
                DATE_DIFF('day', slg_date, DATE_ADD('day', -1, CAST(CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai' AS DATE))) + 1
            )
        ) AS actual_days,

        LEAST(
            DATE_ADD('day', 13, slg_date),
            DATE_ADD('day', -1, CAST(CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai' AS DATE))
        ) AS end_date
    FROM slg_batches
),

-- 3. SLG礼包商品配置
-- 按商品ID+名称去重，防止商品配置重复造成流水翻倍
slg_products AS (
    SELECT DISTINCT
        TRY_CAST(product_id AS BIGINT) AS product_id,
        CAST(product_name AS VARCHAR) AS product_name
    FROM ta_ext.product_id_name_41
    WHERE CAST(product_type_two AS VARCHAR) = 'SLG礼包'
      AND product_id IS NOT NULL
      AND product_name IS NOT NULL
),

-- 4. SLG窗口内活跃玩家
active_users AS (
    SELECT DISTINCT
        b.batch_id,
        CAST(e."#user_id" AS VARCHAR) AS uid
    FROM ta.v_event_41 e
    INNER JOIN batch_window b
      ON TRY_CAST(e.region_id AS BIGINT)
         BETWEEN b.region_start AND b.region_end

    WHERE e."$part_event" = 'in_out_log'
      AND e.domain = 'release'
      AND e."#user_id" IS NOT NULL
      AND e."$part_date" BETWEEN
          '2026-11-11'
          AND CAST(
              LEAST(DATE_ADD('day', -1, CAST(CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai' AS DATE)), DATE '2026-11-29')
              AS VARCHAR
          )
      AND CAST(e."$part_date" AS DATE)
          BETWEEN b.slg_date AND b.end_date
),

-- 5. 每批次活跃人数
active_count AS (
    SELECT
        batch_id,
        COUNT(*) AS active_num
    FROM active_users
    GROUP BY 1
),

-- 6. SLG礼包原始付费记录
pay_raw AS (
    SELECT
        b.batch_id,
        CAST(e."#user_id" AS VARCHAR) AS uid,
        s.product_id,
        s.product_name,

        DATE_DIFF(
            'day',
            b.slg_date,
            CAST(e."$part_date" AS DATE)
        ) + 1 AS slg_day,

        -- payment优先，0时采用token_payment
        CASE
            WHEN COALESCE(
                TRY_CAST(e.payment AS DOUBLE), 0
            ) = 0
            THEN COALESCE(
                TRY_CAST(e.token_payment AS DOUBLE), 0
            )
            ELSE COALESCE(
                TRY_CAST(e.payment AS DOUBLE), 0
            )
        END AS pay_fen

    FROM ta.v_event_41 e

    INNER JOIN batch_window b
      ON TRY_CAST(e.region_id AS BIGINT)
         BETWEEN b.region_start AND b.region_end

    INNER JOIN slg_products s
      ON TRY_CAST(e.product_id AS BIGINT) = s.product_id
     AND CAST(e.product_name AS VARCHAR) = s.product_name

    WHERE e."$part_event" = 'pay_log'
      AND e.domain = 'release'
      AND e."#user_id" IS NOT NULL

      AND e."$part_date" BETWEEN
          '2026-11-11'
          AND CAST(
              LEAST(DATE_ADD('day', -1, CAST(CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Shanghai' AS DATE)), DATE '2026-11-29')
              AS VARCHAR
          )

      AND CAST(e."$part_date" AS DATE)
          BETWEEN b.slg_date AND b.end_date
),

-- 7. 仅保留有效付费
pay_valid AS (
    SELECT
        batch_id,
        uid,
        product_id,
        product_name,
        slg_day,
        CAST(pay_fen AS DOUBLE) / 100.0 AS pay_amount
    FROM pay_raw
    WHERE pay_fen > 0
),

-- 8. 各礼包销售汇总
gift_metrics AS (
    SELECT
        p.batch_id,
        p.product_id,
        p.product_name,

        COUNT(DISTINCT p.uid) AS buyers,

        -- 购买率只统计窗口内有活跃记录的购买玩家
        COUNT(DISTINCT CASE
            WHEN a.uid IS NOT NULL THEN p.uid
        END) AS active_buyers,

        COUNT(*) AS purchase_times,

        SUM(CASE
            WHEN p.slg_day BETWEEN 1 AND 7
            THEN p.pay_amount ELSE 0.0
        END) AS revenue_d1_d7,

        SUM(CASE
            WHEN p.slg_day BETWEEN 8 AND 14
            THEN p.pay_amount ELSE 0.0
        END) AS revenue_d8_d14,

        SUM(p.pay_amount) AS total_revenue

    FROM pay_valid p

    LEFT JOIN active_users a
      ON p.batch_id = a.batch_id
     AND p.uid = a.uid

    GROUP BY 1, 2, 3
),

-- 9. 每批次全部SLG礼包流水
batch_revenue AS (
    SELECT
        batch_id,
        SUM(pay_amount) AS total_slg_revenue
    FROM pay_valid
    GROUP BY 1
)

-- 10. 最终结果
SELECT
    b.batch_id AS "批次",

    b.slg_date AS "SLG进入日期",

    CONCAT(
        CAST(b.region_start AS VARCHAR),
        '-',
        CAST(b.region_end AS VARCHAR)
    ) AS "区服范围",

    b.actual_days AS "实际观察天数",

    g.product_id AS "礼包ID",
    g.product_name AS "礼包名称",

    g.buyers AS "购买人数",
    g.purchase_times AS "购买次数",

    CAST(
        ROUND(
            CAST(g.active_buyers AS DOUBLE)
            / NULLIF(a.active_num, 0),
            4
        ) AS DECIMAL(18,4)
    ) AS "购买率",

    ROUND(
        CAST(g.purchase_times AS DOUBLE)
        / NULLIF(g.buyers, 0),
        2
    ) AS "人均购买次数",

    ROUND(
        g.revenue_d1_d7, 2
    ) AS "D1-D7流水",

    CASE
        WHEN b.actual_days < 8 THEN NULL
        ELSE ROUND(g.revenue_d8_d14, 2)
    END AS "D8-D14流水",

    ROUND(
        g.total_revenue, 2
    ) AS "累计流水",

    CAST(
        ROUND(
            g.total_revenue
            / NULLIF(r.total_slg_revenue, 0),
            4
        ) AS DECIMAL(18,4)
    ) AS "SLG礼包流水占比",

    ROUND(
        g.total_revenue
        / NULLIF(g.buyers, 0),
        2
    ) AS "购买ARPPU"

FROM gift_metrics g

INNER JOIN batch_window b
  ON g.batch_id = b.batch_id

LEFT JOIN active_count a
  ON g.batch_id = a.batch_id

LEFT JOIN batch_revenue r
  ON g.batch_id = r.batch_id

ORDER BY
    b.batch_id,
    g.total_revenue DESC,
    g.product_id
