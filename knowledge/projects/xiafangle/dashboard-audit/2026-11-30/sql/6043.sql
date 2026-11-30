WITH
-- 1. 微信小游戏渠道
wechat_channel AS (
    SELECT DISTINCT
        CAST(channel_id AS varchar) AS channel_id
    FROM ta_ext.channel_id_41
    WHERE channel_name = '微信小游戏'
),

-- 2. 每个角色首次创角信息
first_create AS (
    SELECT
        CAST(vu."#account_id" AS varchar) AS account_id,

        MIN(vu.create_role_time) AS first_create_time,

        MIN_BY(
            COALESCE(
                NULLIF(
                    TRIM(CAST(vu.ad_platform AS varchar)),
                    ''
                ),
                '自然量'
            ),
            vu.create_role_time
        ) AS ad_platform,

        MIN_BY(
            CAST(vu.channel_id AS varchar),
            vu.create_role_time
        ) AS first_channel_id

    FROM ta.v_user_41 vu

    WHERE vu.domain = 'release'
      AND vu."#account_id" IS NOT NULL
      AND TRIM(CAST(vu."#account_id" AS varchar)) <> ''
      AND vu.create_role_time IS NOT NULL

    GROUP BY 1
),

-- 3. 微信小游戏新增角色
new_users AS (
    SELECT
        a.account_id,
        DATE(a.first_create_time) AS new_date

    FROM (
        SELECT
            *,
            CAST(
                DATE(first_create_time) AS varchar
            ) AS "$part_date"
        FROM first_create
    ) a

    JOIN wechat_channel c
      ON a.first_channel_id = c.channel_id

    WHERE ${PartDate:date}
      AND a.ad_platform ${Text:text1}
),

-- 4. 新增角色首日有效支付流水
first_day_pay AS (
    SELECT
        u.account_id,
        u.new_date,

        p."#event_time" AS pay_time,
        p.order_id,
        p.product_id,
        p.product_name,

        TRY_CAST(p.payment AS double) AS payment_cent

    FROM new_users u

    JOIN ta.v_event_41 p
      ON CAST(p."#account_id" AS varchar) = u.account_id
     AND p.domain = 'release'
     AND p."$part_event" = 'pay_log'
     AND p."$part_date" = CAST(u.new_date AS varchar)
     AND TRY_CAST(p.payment AS double) > 0
),

-- 5. 按角色首日实际支付时间排序
pay_order AS (
    SELECT
        *,

        ROW_NUMBER() OVER (
            PARTITION BY
                account_id,
                new_date
            ORDER BY
                pay_time,
                COALESCE(CAST(order_id AS varchar), ''),
                COALESCE(CAST(product_id AS varchar), ''),
                COALESCE(CAST(product_name AS varchar), ''),
                COALESCE(payment_cent, 0)
        ) AS pay_no

    FROM first_day_pay
),

-- 6. 生成每个角色完整首日付费路径
player_path AS (
    SELECT
        account_id,

        COUNT(*) AS pay_count,

        SUM(payment_cent) / 100.0 AS first_day_payment,

        ARRAY_JOIN(
            ARRAY_AGG(
                COALESCE(
                    NULLIF(
                        TRIM(CAST(product_name AS varchar)),
                        ''
                    ),
                    CONCAT(
                        '未知商品ID_',
                        COALESCE(
                            CAST(product_id AS varchar),
                            '空'
                        )
                    )
                )
                ORDER BY pay_no
            ),
            ' → '
        ) AS pay_path

    FROM pay_order

    GROUP BY 1
),

-- 7. 合并首日未付费角色
all_player_path AS (
    SELECT
        u.account_id,

        COALESCE(
            p.pay_count,
            0
        ) AS pay_count,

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

-- 8. 角色首日付费分层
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

-- 9. 各付费分层 × 完整付费路径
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

-- 10. 所有付费分层合并后，按照完整付费路径汇总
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

-- 11. 合并两套付费路径统计
combined_result AS (

    -- 总汇总：不区分付费分层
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

    -- 各付费分层下的路径明细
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

-- 12. 各组内部路径人数排名及占比分母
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

        -- 当前分层总付费角色数，排除免费角色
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

-- 13. 最终结果
SELECT
    payment_layer AS "首日付费分层",

    path_rank AS "路径人数排名",

    pay_path AS "首日付费路径",

    player_count AS "人数",

    -- 付费人数占比（角色维度）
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

    -- 付费金额占比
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