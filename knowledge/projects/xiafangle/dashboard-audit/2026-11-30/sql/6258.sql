
WITH
-- 1. 角色首次创角日期
user_create AS (
    SELECT
        CAST("#account_id" AS VARCHAR) AS pid,
        MIN(DATE(create_role_time)) AS reg_day
    FROM ta.v_user_41
    WHERE domain = 'release'
      AND "#account_id" IS NOT NULL
      AND create_role_time IS NOT NULL
    GROUP BY 1
),

-- 2. 新增角色筛选
cohort AS (
    SELECT
        u.pid,
        u.reg_day
    FROM (
        SELECT
            pid,
            reg_day,
            CAST(reg_day AS VARCHAR) AS "$part_date"
        FROM user_create
    ) u
    WHERE ${PartDate:date}
      AND DATE_ADD('day', 4, u.reg_day) < CURRENT_DATE
),

-- 3. 首日真实现金付费
-- 不限制pay_result
-- 不计入token_payment
first_day_pay AS (
    SELECT
        c.pid,
        c.reg_day,
        SUM(
            COALESCE(TRY_CAST(e.payment AS DOUBLE), 0)
        ) / 100.0000 AS first_pay
    FROM cohort c
    INNER JOIN ta.v_event_41 e
        ON CAST(e."#account_id" AS VARCHAR) = c.pid
       AND e."$part_date" = CAST(c.reg_day AS VARCHAR)
       AND DATE(e."#event_time") = c.reg_day
    WHERE e."$part_event" = 'pay_log'
      AND e.domain = 'release'
      AND TRY_CAST(e.payment AS DOUBLE) > 0
    GROUP BY 1, 2
),

-- 4. 只保留首日付费300元以上
paid_roles AS (
    SELECT
        pid,
        reg_day,
        first_pay,
        CASE
            WHEN first_pay <= 500 THEN 'f_(300,500]'
            WHEN first_pay <= 1000 THEN 'g_(500,1000]'
            ELSE 'h_(1000,+)'
        END AS pay_tier
    FROM first_day_pay
    WHERE first_pay > 300
),

-- 5. 商品二级分类维表
product_cfg AS (
    SELECT
        TRY_CAST(product_id AS BIGINT) AS product_id,
        CAST(product_name AS VARCHAR) AS product_name,

        CASE
            WHEN COUNT(
                DISTINCT NULLIF(
                    TRIM(CAST(product_type_two AS VARCHAR)), ''
                )
            ) > 1
                THEN '分类冲突'
            ELSE MAX(
                NULLIF(
                    TRIM(CAST(product_type_two AS VARCHAR)), ''
                )
            )
        END AS product_type_two

    FROM ta_ext.product_id_name_41
    WHERE product_id IS NOT NULL
      AND product_name IS NOT NULL
    GROUP BY 1, 2
),

-- 6. 前4日实际购买的付费小类
-- 同一个角色同一小类只保留一次
purchase_categories AS (
    SELECT
        p.pid,

        COALESCE(
            cfg.product_type_two,
            '未匹配付费小类'
        ) AS product_type_two,

        MAX(
            CASE
                WHEN cfg.product_type_two IS NULL
                  OR cfg.product_type_two = '分类冲突'
                THEN 1
                ELSE 0
            END
        ) AS is_unmatched

    FROM paid_roles p
    INNER JOIN ta.v_event_41 e
        ON CAST(e."#account_id" AS VARCHAR) = p.pid
       AND e."$part_date" BETWEEN
           CAST(p.reg_day AS VARCHAR)
           AND CAST(
               DATE_ADD('day', 3, p.reg_day) AS VARCHAR
           )
       AND DATE(e."#event_time") BETWEEN
           p.reg_day
           AND DATE_ADD('day', 3, p.reg_day)

    LEFT JOIN product_cfg cfg
        ON TRY_CAST(e.product_id AS BIGINT) = cfg.product_id
       AND CAST(e.product_name AS VARCHAR) = cfg.product_name

    WHERE e."$part_event" = 'pay_log'
      AND e.domain = 'release'

      -- 不限制pay_result
      -- 现金购买、代金券消费都计入
      AND (
          COALESCE(TRY_CAST(e.payment AS DOUBLE), 0) > 0
          OR COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0) > 0
      )

      -- 排除购买代金券本身
      AND COALESCE(cfg.product_type_two, '') <> '代金券'

      -- 排除非钻石直充
      AND (
          COALESCE(CAST(e.product_type AS VARCHAR), '') <> '直充'
          OR STRPOS(
              COALESCE(CAST(e.product_name AS VARCHAR), ''),
              '钻石'
          ) > 0
      )

      -- 未匹配维表时，按商品名称补充排除
      AND STRPOS(
          COALESCE(CAST(e.product_name AS VARCHAR), ''),
          '代金券'
      ) = 0

    GROUP BY
        p.pid,
        COALESCE(
            cfg.product_type_two,
            '未匹配付费小类'
        )
),

-- 7. 生成付费小类组合
-- 按名称排序，保证A+B和B+A是同一组合
product_combo AS (
    SELECT
        pid,

        COUNT(*) AS category_count,

        SUM(is_unmatched) AS unmatched_count,

        ARRAY_JOIN(
            ARRAY_SORT(
                ARRAY_AGG(product_type_two)
            ),
            ' + '
        ) AS category_combo

    FROM purchase_categories
    GROUP BY 1
),

-- 8. D5活跃角色
d5_login AS (
    SELECT DISTINCT
        p.pid
    FROM paid_roles p
    INNER JOIN ta.v_event_41 e
        ON CAST(e."#account_id" AS VARCHAR) = p.pid
       AND e."$part_date" =
           CAST(DATE_ADD('day', 4, p.reg_day) AS VARCHAR)
       AND DATE(e."#event_time") =
           DATE_ADD('day', 4, p.reg_day)

    WHERE e."$part_event" = 'in_out_log'
      AND e.domain = 'release'
),

-- 9. 角色数据
role_data AS (
    SELECT
        p.pid,
        p.pay_tier,
        p.first_pay,

        COALESCE(pc.category_count, 0) AS category_count,
        COALESCE(pc.unmatched_count, 0) AS unmatched_count,

        COALESCE(
            pc.category_combo,
            '未购买有效付费项目'
        ) AS category_combo,

        IF(d.pid IS NOT NULL, 1, 0) AS is_d5_retained

    FROM paid_roles p
    LEFT JOIN product_combo pc
        ON p.pid = pc.pid
    LEFT JOIN d5_login d
        ON p.pid = d.pid
),

-- 10. 付费层整体数据
tier_stats AS (
    SELECT
        pay_tier,
        COUNT(*) AS tier_users,
        SUM(is_d5_retained) AS tier_d5_users
    FROM role_data
    GROUP BY 1
),

-- 11. 付费小类组合数据
combo_stats AS (
    SELECT
        pay_tier,
        category_count,
        unmatched_count,
        category_combo,

        COUNT(*) AS combo_users,
        SUM(is_d5_retained) AS d5_users,
        ROUND(AVG(first_pay), 2) AS avg_first_pay

    FROM role_data
    GROUP BY 1, 2, 3, 4
)

-- 12. 最终输出
SELECT
    a.pay_tier AS "首日付费分层",

    a.category_combo AS "前4日付费小类组合",

    a.category_count AS "付费小类数量",

    a.unmatched_count AS "未匹配或分类冲突小类数",

    b.tier_users AS "该分层总人数",

    a.combo_users AS "组合人数",

    ROUND(
        a.combo_users * 1.0000
        / NULLIF(b.tier_users, 0),
        4
    ) AS "组合人数占比",

    a.avg_first_pay AS "人均首日付费金额",

    a.d5_users AS "D5留存人数",

    ROUND(
        a.d5_users * 1.0000
        / NULLIF(a.combo_users, 0),
        4
    ) AS "D5留存率",

    ROUND(
        b.tier_d5_users * 1.0000
        / NULLIF(b.tier_users, 0),
        4
    ) AS "该分层整体D5留存率",

    ROUND(
        a.d5_users * 1.0000
        / NULLIF(a.combo_users, 0)
        -
        b.tier_d5_users * 1.0000
        / NULLIF(b.tier_users, 0),
        4
    ) AS "留存率差值"

FROM combo_stats a
LEFT JOIN tier_stats b
    ON a.pay_tier = b.pay_tier

ORDER BY
    a.pay_tier,
    a.combo_users DESC,
    a.category_combo
