WITH

-- 1. 商品配置表
product_config AS (
    SELECT
        CAST(product_id AS varchar) AS product_id,
        MAX(CAST(name AS varchar)) AS product_name
    FROM ta_ext.product_id_44
    GROUP BY 1
),

-- 2. 每个角色首次创角信息
first_create AS (
    SELECT
        CAST(vu."#account_id" AS varchar) AS account_id,

        MIN(
            TRY_CAST(vu.create_role_time AS double)
        ) AS first_create_time,

        MIN_BY(
            COALESCE(
                NULLIF(
                    TRIM(CAST(vu.ad_platform AS varchar)),
                    ''
                ),
                '自然量'
            ),
            TRY_CAST(vu.create_role_time AS double)
        ) AS ad_platform,

        MIN_BY(
            CAST(vu.channel_id AS varchar),
            TRY_CAST(vu.create_role_time AS double)
        ) AS first_channel_id

    FROM ta.v_user_44 vu

    WHERE vu.domain = 'release'
      AND vu."#account_id" IS NOT NULL
      AND TRY_CAST(vu.create_role_time AS double) IS NOT NULL

    GROUP BY 1
),

-- 3. 转换角色首次创角时间
first_create_date AS (
    SELECT
        account_id,
        ad_platform,
        first_channel_id,

        CAST(
            FROM_UNIXTIME(
                CASE
                    WHEN first_create_time >= 100000000000
                    THEN first_create_time / 1000.0
                    ELSE first_create_time
                END
            ) AS date
        ) AS new_date

    FROM first_create
),

-- 4. 指定渠道新增角色
new_users AS (
    SELECT
        a.account_id,
        a.new_date

    FROM (
        SELECT
            *,
            CAST(new_date AS varchar) AS "$part_date"
        FROM first_create_date
    ) a

    WHERE ${PartDate:date}
      AND a.ad_platform ${Text:text1}
      AND a.first_channel_id = '3057310'
),

-- 5. 新增首日有效付费流水
first_day_pay AS (
    SELECT
        u.account_id,
        u.new_date,

        p."#event_time" AS pay_time,
        p.order_id,
        p.product_id,

        COALESCE(
            NULLIF(
                TRIM(pc.product_name),
                ''
            ),
            CONCAT(
                '未知商品ID_',
                COALESCE(
                    CAST(p.product_id AS varchar),
                    '空'
                )
            )
        ) AS product_name,

        TRY_CAST(p.payment AS double) AS payment_cent

    FROM new_users u

    JOIN ta.v_event_44 p
      ON CAST(p."#account_id" AS varchar) = u.account_id
     AND p.domain = 'release'
     AND p."$part_event" = 'pay_log'
     AND p."$part_date" = CAST(u.new_date AS varchar)
     AND TRY_CAST(p.payment AS double) > 0

    LEFT JOIN product_config pc
      ON CAST(p.product_id AS varchar) = pc.product_id
),

-- 6. 每个角色首日支付顺序
pay_order AS (
    SELECT
        *,

        ROW_NUMBER() OVER (
            PARTITION BY account_id
            ORDER BY
                pay_time,
                COALESCE(CAST(order_id AS varchar), ''),
                COALESCE(CAST(product_id AS varchar), ''),
                COALESCE(product_name, ''),
                COALESCE(payment_cent, 0)
        ) AS pay_no

    FROM first_day_pay
),

-- 7. 每个角色完整首日付费路径
player_path AS (
    SELECT
        account_id,

        COUNT(*) AS pay_count,

        SUM(payment_cent) / 100.0 AS first_day_payment,

        ARRAY_JOIN(
            ARRAY_AGG(
                product_name
                ORDER BY pay_no
            ),
            ' → '
        ) AS pay_path

    FROM pay_order

    GROUP BY 1
),

-- 8. 合并首日未付费玩家
all_player_path AS (
    SELECT
        u.account_id,

        COALESCE(p.pay_count, 0) AS pay_count,

        COALESCE(
            p.first_day_payment,
            0
        ) AS first_day_payment,

        COALESCE(
            p.pay_path,
            '无付费'
        ) AS pay_path

    FROM new_users u

    LEFT JOIN player_path p
      ON u.account_id = p.account_id
),

-- 9. 首日付费分层
player_layer AS (
    SELECT
        *,

        CASE
            WHEN first_day_payment = 0
                THEN 'a_R0_免费'
            WHEN first_day_payment <= 6
                THEN 'b_(0,6]'
            WHEN first_day_payment <= 30
                THEN 'c_(6,30]'
            WHEN first_day_payment <= 100
                THEN 'd_(30,100]'
            WHEN first_day_payment <= 300
                THEN 'e_(100,300]'
            WHEN first_day_payment <= 500
                THEN 'f_(300,500]'
            WHEN first_day_payment <= 1000
                THEN 'g_(500,1000]'
            ELSE 'h_1000+'
        END AS payment_layer

    FROM all_player_path
),

-- 10. 付费分层 × 完整付费路径
path_detail AS (
    SELECT
        payment_layer,
        pay_path,

        COUNT(DISTINCT account_id) AS player_count,

        SUM(pay_count) AS total_pay_count,

        ROUND(
            SUM(first_day_payment),
            2
        ) AS total_payment,

        ROUND(
            AVG(first_day_payment),
            2
        ) AS avg_payment

    FROM player_layer

    GROUP BY
        payment_layer,
        pay_path
),

-- 11. 总汇总 × 完整付费路径
total_path_detail AS (
    SELECT
        '总汇总' AS payment_layer,
        pay_path,

        COUNT(DISTINCT account_id) AS player_count,

        SUM(pay_count) AS total_pay_count,

        ROUND(
            SUM(first_day_payment),
            2
        ) AS total_payment,

        ROUND(
            AVG(first_day_payment),
            2
        ) AS avg_payment

    FROM player_layer

    GROUP BY pay_path
),

-- 12. 合并两套路径统计
combined_result AS (

    SELECT
        payment_layer,
        0 AS row_type,
        pay_path,
        player_count,
        total_pay_count,
        total_payment,
        avg_payment

    FROM total_path_detail

    UNION ALL

    SELECT
        payment_layer,
        1 AS row_type,
        pay_path,
        player_count,
        total_pay_count,
        total_payment,
        avg_payment

    FROM path_detail
),

-- 13. 各组内部路径人数排名及占比分母
final_ranked AS (
    SELECT
        *,

        ROW_NUMBER() OVER (
            PARTITION BY payment_layer
            ORDER BY
                player_count DESC,
                total_payment DESC,
                pay_path
        ) AS path_rank,

        -- 当前分层总付费人数，排除免费玩家
        SUM(
            CASE
                WHEN total_pay_count > 0
                THEN player_count
                ELSE 0
            END
        ) OVER (
            PARTITION BY payment_layer
        ) AS layer_pay_player_count,

        -- 当前分层总付费金额
        SUM(total_payment) OVER (
            PARTITION BY payment_layer
        ) AS layer_total_payment

    FROM combined_result
)

-- 14. 最终结果
SELECT
    payment_layer AS "首日付费分层",

    path_rank AS "路径人数排名",

    pay_path AS "首日付费路径",

    player_count AS "人数",

    -- 新增：付费人数占比
    CONCAT(
        CAST(
            COALESCE(
                ROUND(
                    CASE
                        WHEN total_pay_count > 0
                        THEN player_count * 100.0
                            / NULLIF(layer_pay_player_count, 0)
                        ELSE 0.0
                    END,
                    2
                ),
                0.0
            ) AS varchar
        ),
        '%'
    ) AS "付费人数占比",

    total_pay_count AS "总付费次数",

    total_payment AS "首日付费总金额",

    -- 新增：付费金额占比
    CONCAT(
        CAST(
            COALESCE(
                ROUND(
                    total_payment * 100.0
                    / NULLIF(layer_total_payment, 0),
                    2
                ),
                0.0
            ) AS varchar
        ),
        '%'
    ) AS "付费金额占比",

    avg_payment AS "人均首日付费金额"

FROM final_ranked

ORDER BY
    row_type,
    payment_layer,
    path_rank;