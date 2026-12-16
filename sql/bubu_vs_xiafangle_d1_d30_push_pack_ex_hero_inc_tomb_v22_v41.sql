-- 一步两步（2024年11月新增，v22） vs 下方了（2026年11月满D30新增，v41）
-- 合并单条 SQL（双边对称消费口径版）：D1~D30 游戏整体LTV、推送礼包LTV 及 推送礼包明细与单价对比
-- 口径说明（双边严格对称 · 实际消费口径）：
--   1. 主体：角色维度（#account_id），正式服 domain = 'release'，全渠道。
--   2. 成熟样本：仅纳入已完整走满 D1~D30 的新增角色（create_date + 29 <= 昨日）；
--      一步两步为 2024-11-01~2024-11-30，下方了自动覆盖 2026-11-01~满D30日。
--   3. 金额口径（均为实际消费口径，单位元，剔除购买代金券/金券本身避免重复计价）：
--      - 一步两步（v22）：剔除购买金券（product_type <> 'PayStoreVoucher'）；
--        现金直购取 payment / 100；代金券消耗（change_reason = 5 且 payment = 0）优先按 product_id 关联历史现金订单（2024-09-01~2025-01-31）中位单价，未命中时仅对历史单价唯一的 product_name 兜底。
--      - 下方了（v41）：剔除购买代金券（product_type_two <> '代金券'，非钻石直充除外）；
--        现金优先（payment > 0 取 payment / 100），否则取代币消费（token_payment > 0 取 token_payment / 100）。
--   4. 推送礼包范围：
--      - 一步两步（v22）：20 个精确推送礼包名（含冰川礼包1~9、海岛/冒险终身限购及各补给包），同时兼容 product_type 含 '推送'。
--      - 下方了（v41）：剔除「英雄推送礼包」（保留在大盘总收入中），纳入其余事件礼包/推送分类及「古墓探秘」（product_type_two = '古墓探秘' / 原始 product_type = '古墓探秘礼包'）。
--   5. 生命周期节点：D1 / D7 / D14 / D21 / D30，支持拆分 D1 | D2~7 | D8-14 | D15-21 | D22-30 并计算全量LTV倍率贡献。
--   6. 引擎：数数科技 TrinoSQL（禁用 WITH / USING）。

SELECT
    t."项目",
    t."样本创角区间",
    t."满D30新增人数",
    t."行类型",
    t."推送分类",
    t."原始product_type",
    t."商品ID",
    t."礼包名称",
    t."单价",
    t."游戏D1_LTV",
    t."游戏D7_LTV",
    t."游戏D14_LTV",
    t."游戏D21_LTV",
    t."游戏D30_LTV",
    t."推送礼包D1_LTV",
    t."推送礼包D7_LTV",
    t."推送礼包D14_LTV",
    t."推送礼包D21_LTV",
    t."推送礼包D30_LTV",
    t."推送礼包占D30总LTV比",
    t."明细D1_LTV",
    t."明细D7_LTV",
    t."明细D14_LTV",
    t."明细D21_LTV",
    t."明细D30_LTV",
    t."D30付费人数",
    t."D30付费次数",
    t."D30付费金额",
    t."人均购买次数",
    t."D30渗透率",
    t."占推送礼包D30金额比",
    t."占游戏D30总LTV比"
FROM
(
    -- ==================== 1. 一步两步（2024年11月新增，v22：含金券消耗 change_reason=5，剔除买金券） ====================
    SELECT
        1 AS game_sort,
        CASE WHEN w.is_push_sum = 1 THEN 0 ELSE 1 END AS row_sort,
        w.row_d30_amt AS sort_amt,
        '一步两步(24.11含券消耗)' AS "项目",
        u.sample_range AS "样本创角区间",
        u.new_users AS "满D30新增人数",
        CASE WHEN w.is_push_sum = 1 THEN '汇总' ELSE '明细' END AS "行类型",
        CASE WHEN w.is_push_sum = 1 THEN '全部推送礼包' ELSE '推送' END AS "推送分类",
        w.raw_product_types AS "原始product_type",
        CASE WHEN w.is_push_sum = 1 THEN NULL ELSE w.product_ids END AS "商品ID",
        CASE WHEN w.is_push_sum = 1 THEN '全部推送礼包汇总' ELSE w.product_name END AS "礼包名称",
        CASE WHEN w.is_push_sum = 1 THEN CAST(NULL AS DOUBLE) ELSE w.unit_price END AS "单价",
        ROUND(COALESCE(w.game_d1_amt,  0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "游戏D1_LTV",
        ROUND(COALESCE(w.game_d7_amt,  0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "游戏D7_LTV",
        ROUND(COALESCE(w.game_d14_amt, 0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "游戏D14_LTV",
        ROUND(COALESCE(w.game_d21_amt, 0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "游戏D21_LTV",
        ROUND(COALESCE(w.game_d30_amt, 0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "游戏D30_LTV",
        ROUND(COALESCE(w.push_d1_amt,  0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "推送礼包D1_LTV",
        ROUND(COALESCE(w.push_d7_amt,  0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "推送礼包D7_LTV",
        ROUND(COALESCE(w.push_d14_amt, 0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "推送礼包D14_LTV",
        ROUND(COALESCE(w.push_d21_amt, 0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "推送礼包D21_LTV",
        ROUND(COALESCE(w.push_d30_amt, 0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "推送礼包D30_LTV",
        ROUND(COALESCE(w.push_d30_amt, 0.0) * 1.0000 / NULLIF(w.game_d30_amt, 0), 4) AS "推送礼包占D30总LTV比",
        ROUND(COALESCE(w.row_d1_amt,   0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "明细D1_LTV",
        ROUND(COALESCE(w.row_d7_amt,   0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "明细D7_LTV",
        ROUND(COALESCE(w.row_d14_amt,  0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "明细D14_LTV",
        ROUND(COALESCE(w.row_d21_amt,  0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "明细D21_LTV",
        ROUND(COALESCE(w.row_d30_amt,  0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "明细D30_LTV",
        w.d30_payers AS "D30付费人数",
        w.d30_orders AS "D30付费次数",
        ROUND(COALESCE(w.row_d30_amt, 0.0), 2) AS "D30付费金额",
        ROUND(w.d30_orders * 1.0000 / NULLIF(w.d30_payers, 0), 2) AS "人均购买次数",
        ROUND(w.d30_payers * 1.0000 / NULLIF(u.new_users, 0), 4) AS "D30渗透率",
        ROUND(COALESCE(w.row_d30_amt, 0.0) * 1.0000 / NULLIF(w.push_d30_amt, 0), 4) AS "占推送礼包D30金额比",
        ROUND(COALESCE(w.row_d30_amt, 0.0) * 1.0000 / NULLIF(w.game_d30_amt, 0), 4) AS "占游戏D30总LTV比"
    FROM
    (
        SELECT
            g.is_game_total,
            g.is_push_sum,
            g.is_push,
            g.product_name,
            g.unit_price,
            g.raw_product_types,
            g.product_ids,
            g.d30_payers,
            g.d30_orders,
            g.d1_amt  AS row_d1_amt,
            g.d7_amt  AS row_d7_amt,
            g.d14_amt AS row_d14_amt,
            g.d21_amt AS row_d21_amt,
            g.d30_amt AS row_d30_amt,
            MAX(CASE WHEN g.is_game_total = 1 THEN g.d1_amt  END) OVER () AS game_d1_amt,
            MAX(CASE WHEN g.is_game_total = 1 THEN g.d7_amt  END) OVER () AS game_d7_amt,
            MAX(CASE WHEN g.is_game_total = 1 THEN g.d14_amt END) OVER () AS game_d14_amt,
            MAX(CASE WHEN g.is_game_total = 1 THEN g.d21_amt END) OVER () AS game_d21_amt,
            MAX(CASE WHEN g.is_game_total = 1 THEN g.d30_amt END) OVER () AS game_d30_amt,
            MAX(CASE WHEN g.is_game_total = 0 AND g.is_push_sum = 1 AND g.is_push = 1 THEN g.d1_amt  END) OVER () AS push_d1_amt,
            MAX(CASE WHEN g.is_game_total = 0 AND g.is_push_sum = 1 AND g.is_push = 1 THEN g.d7_amt  END) OVER () AS push_d7_amt,
            MAX(CASE WHEN g.is_game_total = 0 AND g.is_push_sum = 1 AND g.is_push = 1 THEN g.d14_amt END) OVER () AS push_d14_amt,
            MAX(CASE WHEN g.is_game_total = 0 AND g.is_push_sum = 1 AND g.is_push = 1 THEN g.d21_amt END) OVER () AS push_d21_amt,
            MAX(CASE WHEN g.is_game_total = 0 AND g.is_push_sum = 1 AND g.is_push = 1 THEN g.d30_amt END) OVER () AS push_d30_amt
        FROM
        (
            SELECT
                GROUPING(base.is_push) AS is_game_total,
                GROUPING(base.product_name) AS is_push_sum,
                base.is_push,
                base.product_name,
                base.unit_price,
                ARRAY_JOIN(
                    ARRAY_SORT(
                        ARRAY_AGG(
                            DISTINCT CASE
                                WHEN base.is_push = 1 THEN base.raw_product_type
                                ELSE NULL
                            END
                        )
                    ),
                    ','
                ) AS raw_product_types,
                ARRAY_JOIN(
                    ARRAY_SORT(
                        ARRAY_AGG(
                            DISTINCT CASE
                                WHEN base.is_push = 1 THEN base.product_id_str
                                ELSE NULL
                            END
                        )
                    ),
                    ','
                ) AS product_ids,
                COUNT(DISTINCT CASE WHEN base.is_push = 1 THEN base.account_id END) AS d30_payers,
                COUNT(CASE WHEN base.is_push = 1 THEN 1 END) AS d30_orders,
                SUM(CASE WHEN base.life_day <= 1  THEN base.pay_amt ELSE 0.0 END) AS d1_amt,
                SUM(CASE WHEN base.life_day <= 7  THEN base.pay_amt ELSE 0.0 END) AS d7_amt,
                SUM(CASE WHEN base.life_day <= 14 THEN base.pay_amt ELSE 0.0 END) AS d14_amt,
                SUM(CASE WHEN base.life_day <= 21 THEN base.pay_amt ELSE 0.0 END) AS d21_amt,
                SUM(base.pay_amt) AS d30_amt
            FROM
            (
                SELECT
                    raw_p.account_id,
                    raw_p.life_day,
                    raw_p.pay_amt,
                    raw_p.is_push,
                    raw_p.raw_product_type,
                    raw_p.product_id_str,
                    CASE
                        WHEN raw_p.is_push = 1 THEN raw_p.product_name
                        ELSE '__NON_PUSH__'
                    END AS product_name,
                    CASE
                        WHEN raw_p.is_push = 1 THEN ROUND(raw_p.pay_amt, 2)
                        ELSE CAST(-1.0 AS DOUBLE)
                    END AS unit_price
                FROM
                (
                    SELECT
                        c.account_id,
                        DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 AS life_day,
                        CASE
                            -- 现金直购优先取真实 payment/100
                            WHEN COALESCE(TRY_CAST(e."payment" AS DOUBLE), 0.0) > 0.0
                                THEN COALESCE(TRY_CAST(e."payment" AS DOUBLE), 0.0) / 100.0000
                            -- 代金券消耗（change_reason = 5）：优先按 product_id 关联历史现金中位单价，其次按单价唯一 product_name 兜底
                            WHEN TRY_CAST(TRY_CAST(e."change_reason" AS DOUBLE) AS INTEGER) = 5
                                THEN COALESCE(bp_id.ref_price, bp_nm.ref_price, 0.0)
                            ELSE 0.0
                        END AS pay_amt,
                        COALESCE(NULLIF(TRIM(CAST(e."product_type" AS VARCHAR)), ''), '未获取') AS raw_product_type,
                        NULLIF(
                            COALESCE(
                                CAST(TRY_CAST(e."product_id" AS BIGINT) AS VARCHAR),
                                TRIM(CAST(e."product_id" AS VARCHAR))
                            ),
                            ''
                        ) AS product_id_str,
                        COALESCE(NULLIF(TRIM(CAST(e."product_name" AS VARCHAR)), ''), '未获取') AS product_name,
                        CASE
                            WHEN TRIM(CAST(e."product_name" AS VARCHAR)) IN
                                (
                                    '冒险终身限购',
                                    '海岛终身限购',
                                    '星辰石礼包',
                                    '稀有升星补给',
                                    '加速卡礼包',
                                    '超值晶石补给',
                                    '超值许愿补给',
                                    '营地石补给',
                                    '木材礼包',
                                    '养成补给包',
                                    '突破石补给',
                                    '冰川礼包1',
                                    '冰川礼包2',
                                    '冰川礼包3',
                                    '冰川礼包4',
                                    '冰川礼包5',
                                    '冰川礼包6',
                                    '冰川礼包7',
                                    '冰川礼包8',
                                    '冰川礼包9'
                                )
                              OR STRPOS(COALESCE(TRIM(CAST(e."product_type" AS VARCHAR)), ''), '推送') > 0
                                THEN 1
                            ELSE 0
                        END AS is_push
                    FROM ta.v_event_22 e
                    INNER JOIN
                    (
                        SELECT
                            CAST("#account_id" AS VARCHAR) AS account_id,
                            MIN(DATE(FROM_UNIXTIME(TRY_CAST("create_role_time" AS DOUBLE)))) AS create_date
                        FROM ta.v_user_22
                        WHERE "domain" = 'release'
                          AND "#account_id" IS NOT NULL
                          AND TRY_CAST("create_role_time" AS DOUBLE) IS NOT NULL
                          AND DATE(FROM_UNIXTIME(TRY_CAST("create_role_time" AS DOUBLE))) BETWEEN DATE '2024-11-01' AND DATE '2024-11-30'
                          AND DATE_ADD('day', 29, DATE(FROM_UNIXTIME(TRY_CAST("create_role_time" AS DOUBLE)))) <= DATE_ADD('day', -1, CURRENT_DATE)
                        GROUP BY CAST("#account_id" AS VARCHAR)
                    ) c
                        ON CAST(e."#account_id" AS VARCHAR) = c.account_id
                    LEFT JOIN
                    (
                        -- 历史现金单价字典（主关联键：product_id，覆盖 2024-09-01 ~ 2025-01-31 正式服真实付费）
                        SELECT
                            NULLIF(
                                COALESCE(
                                    CAST(TRY_CAST("product_id" AS BIGINT) AS VARCHAR),
                                    TRIM(CAST("product_id" AS VARCHAR))
                                ),
                                ''
                            ) AS product_id_str,
                            ROUND(APPROX_PERCENTILE(TRY_CAST("payment" AS DOUBLE) / 100.0000, 0.5), 2) AS ref_price
                        FROM ta.v_event_22
                        WHERE "$part_event" = 'pay_log'
                          AND "domain" = 'release'
                          AND "$part_date" BETWEEN '2024-09-01' AND '2025-01-31'
                          AND COALESCE(TRY_CAST("payment" AS DOUBLE), 0.0) > 0.0
                          AND COALESCE(TRIM(CAST("product_type" AS VARCHAR)), '') <> 'PayStoreVoucher'
                          AND NULLIF(
                                  COALESCE(
                                      CAST(TRY_CAST("product_id" AS BIGINT) AS VARCHAR),
                                      TRIM(CAST("product_id" AS VARCHAR))
                                  ),
                                  ''
                              ) IS NOT NULL
                        GROUP BY
                            NULLIF(
                                COALESCE(
                                    CAST(TRY_CAST("product_id" AS BIGINT) AS VARCHAR),
                                    TRIM(CAST("product_id" AS VARCHAR))
                                ),
                                ''
                            )
                    ) bp_id
                        ON NULLIF(
                               COALESCE(
                                   CAST(TRY_CAST(e."product_id" AS BIGINT) AS VARCHAR),
                                   TRIM(CAST(e."product_id" AS VARCHAR))
                               ),
                               ''
                           ) = bp_id.product_id_str
                    LEFT JOIN
                    (
                        -- 兜底字典：仅当历史现金单价唯一（MIN=MAX）时按 product_name 补价，防止同名多档串价
                        SELECT
                            TRIM(CAST("product_name" AS VARCHAR)) AS product_name,
                            ROUND(MAX(TRY_CAST("payment" AS DOUBLE) / 100.0000), 2) AS ref_price
                        FROM ta.v_event_22
                        WHERE "$part_event" = 'pay_log'
                          AND "domain" = 'release'
                          AND "$part_date" BETWEEN '2024-09-01' AND '2025-01-31'
                          AND COALESCE(TRY_CAST("payment" AS DOUBLE), 0.0) > 0.0
                          AND COALESCE(TRIM(CAST("product_type" AS VARCHAR)), '') <> 'PayStoreVoucher'
                          AND NULLIF(TRIM(CAST("product_name" AS VARCHAR)), '') IS NOT NULL
                        GROUP BY TRIM(CAST("product_name" AS VARCHAR))
                        HAVING ROUND(MIN(TRY_CAST("payment" AS DOUBLE) / 100.0000), 2) = ROUND(MAX(TRY_CAST("payment" AS DOUBLE) / 100.0000), 2)
                    ) bp_nm
                        ON TRIM(CAST(e."product_name" AS VARCHAR)) = bp_nm.product_name
                    WHERE e."$part_event" = 'pay_log'
                      AND e."domain" = 'release'
                      AND e."#account_id" IS NOT NULL
                      AND e."$part_date" BETWEEN '2024-11-01' AND '2024-12-30'
                      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) BETWEEN 0 AND 29
                      -- 剔除购买金券本身，避免与 change_reason=5 金券消耗重复计价
                      AND COALESCE(TRIM(CAST(e."product_type" AS VARCHAR)), '') <> 'PayStoreVoucher'
                      AND (
                          COALESCE(TRY_CAST(e."payment" AS DOUBLE), 0.0) > 0.0
                          OR TRY_CAST(TRY_CAST(e."change_reason" AS DOUBLE) AS INTEGER) = 5
                      )
                ) raw_p
                WHERE raw_p.pay_amt > 0.0
            ) base
            GROUP BY GROUPING SETS
            (
                (),
                (base.is_push),
                (base.is_push, base.product_name, base.unit_price)
            )
        ) g
    ) w
    CROSS JOIN
    (
        SELECT
            COUNT(*) AS new_users,
            CONCAT(CAST(MIN(create_date) AS VARCHAR), ' ~ ', CAST(MAX(create_date) AS VARCHAR)) AS sample_range
        FROM
        (
            SELECT
                CAST("#account_id" AS VARCHAR) AS account_id,
                MIN(DATE(FROM_UNIXTIME(TRY_CAST("create_role_time" AS DOUBLE)))) AS create_date
            FROM ta.v_user_22
            WHERE "domain" = 'release'
              AND "#account_id" IS NOT NULL
              AND TRY_CAST("create_role_time" AS DOUBLE) IS NOT NULL
              AND DATE(FROM_UNIXTIME(TRY_CAST("create_role_time" AS DOUBLE))) BETWEEN DATE '2024-11-01' AND DATE '2024-11-30'
              AND DATE_ADD('day', 29, DATE(FROM_UNIXTIME(TRY_CAST("create_role_time" AS DOUBLE)))) <= DATE_ADD('day', -1, CURRENT_DATE)
            GROUP BY CAST("#account_id" AS VARCHAR)
        ) bb_u
    ) u
    WHERE w.is_game_total = 0
      AND w.is_push = 1

    UNION ALL

    -- ==================== 2. 下方了（2026年11月满D30新增，v41：剔除英雄推送礼包，加入古墓探秘，消费口径含代币） ====================
    SELECT
        2 AS game_sort,
        CASE WHEN w.is_push_sum = 1 THEN 0 ELSE 1 END AS row_sort,
        w.row_d30_amt AS sort_amt,
        '下方了(26.11满D30)' AS "项目",
        u.sample_range AS "样本创角区间",
        u.new_users AS "满D30新增人数",
        CASE WHEN w.is_push_sum = 1 THEN '汇总' ELSE '明细' END AS "行类型",
        CASE WHEN w.is_push_sum = 1 THEN '全部推送礼包(去英雄+含古墓)' ELSE w.push_cat END AS "推送分类",
        w.raw_product_types AS "原始product_type",
        CASE WHEN w.is_push_sum = 1 THEN NULL ELSE w.product_ids END AS "商品ID",
        CASE WHEN w.is_push_sum = 1 THEN '全部推送礼包汇总' ELSE w.product_name END AS "礼包名称",
        CASE WHEN w.is_push_sum = 1 THEN CAST(NULL AS DOUBLE) ELSE w.unit_price END AS "单价",
        ROUND(COALESCE(w.game_d1_amt,  0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "游戏D1_LTV",
        ROUND(COALESCE(w.game_d7_amt,  0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "游戏D7_LTV",
        ROUND(COALESCE(w.game_d14_amt, 0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "游戏D14_LTV",
        ROUND(COALESCE(w.game_d21_amt, 0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "游戏D21_LTV",
        ROUND(COALESCE(w.game_d30_amt, 0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "游戏D30_LTV",
        ROUND(COALESCE(w.push_d1_amt,  0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "推送礼包D1_LTV",
        ROUND(COALESCE(w.push_d7_amt,  0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "推送礼包D7_LTV",
        ROUND(COALESCE(w.push_d14_amt, 0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "推送礼包D14_LTV",
        ROUND(COALESCE(w.push_d21_amt, 0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "推送礼包D21_LTV",
        ROUND(COALESCE(w.push_d30_amt, 0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "推送礼包D30_LTV",
        ROUND(COALESCE(w.push_d30_amt, 0.0) * 1.0000 / NULLIF(w.game_d30_amt, 0), 4) AS "推送礼包占D30总LTV比",
        ROUND(COALESCE(w.row_d1_amt,   0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "明细D1_LTV",
        ROUND(COALESCE(w.row_d7_amt,   0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "明细D7_LTV",
        ROUND(COALESCE(w.row_d14_amt,  0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "明细D14_LTV",
        ROUND(COALESCE(w.row_d21_amt,  0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "明细D21_LTV",
        ROUND(COALESCE(w.row_d30_amt,  0.0) * 1.0000 / NULLIF(u.new_users, 0), 4) AS "明细D30_LTV",
        w.d30_payers AS "D30付费人数",
        w.d30_orders AS "D30付费次数",
        ROUND(COALESCE(w.row_d30_amt, 0.0), 2) AS "D30付费金额",
        ROUND(w.d30_orders * 1.0000 / NULLIF(w.d30_payers, 0), 2) AS "人均购买次数",
        ROUND(w.d30_payers * 1.0000 / NULLIF(u.new_users, 0), 4) AS "D30渗透率",
        ROUND(COALESCE(w.row_d30_amt, 0.0) * 1.0000 / NULLIF(w.push_d30_amt, 0), 4) AS "占推送礼包D30金额比",
        ROUND(COALESCE(w.row_d30_amt, 0.0) * 1.0000 / NULLIF(w.game_d30_amt, 0), 4) AS "占游戏D30总LTV比"
    FROM
    (
        SELECT
            g.is_game_total,
            g.is_push_sum,
            g.is_push,
            g.push_cat,
            g.product_name,
            g.unit_price,
            g.raw_product_types,
            g.product_ids,
            g.d30_payers,
            g.d30_orders,
            g.d1_amt  AS row_d1_amt,
            g.d7_amt  AS row_d7_amt,
            g.d14_amt AS row_d14_amt,
            g.d21_amt AS row_d21_amt,
            g.d30_amt AS row_d30_amt,
            MAX(CASE WHEN g.is_game_total = 1 THEN g.d1_amt  END) OVER () AS game_d1_amt,
            MAX(CASE WHEN g.is_game_total = 1 THEN g.d7_amt  END) OVER () AS game_d7_amt,
            MAX(CASE WHEN g.is_game_total = 1 THEN g.d14_amt END) OVER () AS game_d14_amt,
            MAX(CASE WHEN g.is_game_total = 1 THEN g.d21_amt END) OVER () AS game_d21_amt,
            MAX(CASE WHEN g.is_game_total = 1 THEN g.d30_amt END) OVER () AS game_d30_amt,
            MAX(CASE WHEN g.is_game_total = 0 AND g.is_push_sum = 1 AND g.is_push = 1 THEN g.d1_amt  END) OVER () AS push_d1_amt,
            MAX(CASE WHEN g.is_game_total = 0 AND g.is_push_sum = 1 AND g.is_push = 1 THEN g.d7_amt  END) OVER () AS push_d7_amt,
            MAX(CASE WHEN g.is_game_total = 0 AND g.is_push_sum = 1 AND g.is_push = 1 THEN g.d14_amt END) OVER () AS push_d14_amt,
            MAX(CASE WHEN g.is_game_total = 0 AND g.is_push_sum = 1 AND g.is_push = 1 THEN g.d21_amt END) OVER () AS push_d21_amt,
            MAX(CASE WHEN g.is_game_total = 0 AND g.is_push_sum = 1 AND g.is_push = 1 THEN g.d30_amt END) OVER () AS push_d30_amt
        FROM
        (
            SELECT
                GROUPING(base.is_push) AS is_game_total,
                GROUPING(base.product_name) AS is_push_sum,
                base.is_push,
                base.push_cat,
                base.product_name,
                base.unit_price,
                ARRAY_JOIN(
                    ARRAY_SORT(
                        ARRAY_AGG(
                            DISTINCT CASE
                                WHEN base.is_push = 1 THEN base.raw_product_type
                                ELSE NULL
                            END
                        )
                    ),
                    ','
                ) AS raw_product_types,
                ARRAY_JOIN(
                    ARRAY_SORT(
                        ARRAY_AGG(
                            DISTINCT CASE
                                WHEN base.is_push = 1 THEN base.product_id_str
                                ELSE NULL
                            END
                        )
                    ),
                    ','
                ) AS product_ids,
                COUNT(DISTINCT CASE WHEN base.is_push = 1 THEN base.account_id END) AS d30_payers,
                COUNT(CASE WHEN base.is_push = 1 THEN 1 END) AS d30_orders,
                SUM(CASE WHEN base.life_day <= 1  THEN base.pay_amt ELSE 0.0 END) AS d1_amt,
                SUM(CASE WHEN base.life_day <= 7  THEN base.pay_amt ELSE 0.0 END) AS d7_amt,
                SUM(CASE WHEN base.life_day <= 14 THEN base.pay_amt ELSE 0.0 END) AS d14_amt,
                SUM(CASE WHEN base.life_day <= 21 THEN base.pay_amt ELSE 0.0 END) AS d21_amt,
                SUM(base.pay_amt) AS d30_amt
            FROM
            (
                SELECT
                    raw_p.account_id,
                    raw_p.life_day,
                    raw_p.pay_amt,
                    raw_p.is_push,
                    raw_p.raw_product_type,
                    raw_p.product_id_str,
                    CASE
                        WHEN raw_p.is_push = 1 THEN raw_p.push_cat
                        ELSE '__NON_PUSH__'
                    END AS push_cat,
                    CASE
                        WHEN raw_p.is_push = 1 THEN raw_p.product_name
                        ELSE '__NON_PUSH__'
                    END AS product_name,
                    CASE
                        WHEN raw_p.is_push = 1 THEN ROUND(raw_p.pay_amt, 2)
                        ELSE CAST(-1.0 AS DOUBLE)
                    END AS unit_price
                FROM
                (
                    SELECT
                        c.account_id,
                        DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 AS life_day,
                        CASE
                            WHEN COALESCE(TRY_CAST(e."payment" AS DOUBLE), 0.0) > 0.0
                                THEN COALESCE(TRY_CAST(e."payment" AS DOUBLE), 0.0)
                            WHEN COALESCE(TRY_CAST(e."token_payment" AS DOUBLE), 0.0) > 0.0
                                THEN COALESCE(TRY_CAST(e."token_payment" AS DOUBLE), 0.0)
                            ELSE 0.0
                        END / 100.0000 AS pay_amt,
                        COALESCE(NULLIF(TRIM(CAST(e."product_type" AS VARCHAR)), ''), '未获取') AS raw_product_type,
                        NULLIF(
                            COALESCE(
                                CAST(TRY_CAST(e."product_id" AS BIGINT) AS VARCHAR),
                                TRIM(CAST(e."product_id" AS VARCHAR))
                            ),
                            ''
                        ) AS product_id_str,
                        CASE
                            WHEN COALESCE(TRIM(cfg.product_type_two), '') = '英雄推送礼包'
                                THEN 0
                            WHEN COALESCE(
                                     NULLIF(TRIM(cfg.product_type_one), ''),
                                     NULLIF(TRIM(CAST(e."product_type" AS VARCHAR)), ''),
                                     ''
                                 ) = '事件礼包'
                              OR STRPOS(COALESCE(TRIM(cfg.product_type_two), ''), '推送') > 0
                              OR COALESCE(TRIM(cfg.product_type_two), '') = '古墓探秘'
                              OR COALESCE(TRIM(CAST(e."product_type" AS VARCHAR)), '') = '古墓探秘礼包'
                                THEN 1
                            ELSE 0
                        END AS is_push,
                        COALESCE(
                            NULLIF(TRIM(cfg.product_type_two), ''),
                            NULLIF(TRIM(CAST(e."product_type" AS VARCHAR)), ''),
                            '未获取'
                        ) AS push_cat,
                        COALESCE(NULLIF(TRIM(CAST(e."product_name" AS VARCHAR)), ''), '未获取') AS product_name
                    FROM ta.v_event_41 e
                    INNER JOIN
                    (
                        SELECT
                            CAST("#account_id" AS VARCHAR) AS account_id,
                            MIN(DATE("create_role_time")) AS create_date
                        FROM ta.v_user_41
                        WHERE "domain" = 'release'
                          AND "#account_id" IS NOT NULL
                          AND "create_role_time" IS NOT NULL
                          AND DATE("create_role_time") BETWEEN DATE '2026-11-01' AND DATE '2026-11-30'
                          AND DATE_ADD('day', 29, DATE("create_role_time")) <= DATE_ADD('day', -1, CURRENT_DATE)
                        GROUP BY CAST("#account_id" AS VARCHAR)
                    ) c
                        ON CAST(e."#account_id" AS VARCHAR) = c.account_id
                    LEFT JOIN
                    (
                        SELECT
                            TRY_CAST("product_id" AS BIGINT) AS product_id,
                            CAST("product_name" AS VARCHAR) AS product_name,
                            MAX(CAST("product_type_one" AS VARCHAR)) AS product_type_one,
                            MAX(CAST("product_type_two" AS VARCHAR)) AS product_type_two
                        FROM ta_ext.product_id_name_41
                        WHERE "product_id" IS NOT NULL
                          AND "product_name" IS NOT NULL
                        GROUP BY
                            TRY_CAST("product_id" AS BIGINT),
                            CAST("product_name" AS VARCHAR)
                    ) cfg
                        ON TRY_CAST(e."product_id" AS BIGINT) = cfg.product_id
                       AND CAST(e."product_name" AS VARCHAR) = cfg.product_name
                    WHERE e."$part_event" = 'pay_log'
                      AND e."domain" = 'release'
                      AND e."#account_id" IS NOT NULL
                      AND e."$part_date" >= '2026-11-01'
                      AND e."$part_date" <= CAST(LEAST(DATE '2026-12-31', CURRENT_DATE) AS VARCHAR)
                      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) BETWEEN 0 AND 29
                      AND COALESCE(TRIM(cfg.product_type_two), '') <> '代金券'
                      AND (
                          COALESCE(TRIM(CAST(e."product_type" AS VARCHAR)), '') <> '直充'
                          OR STRPOS(COALESCE(CAST(e."product_name" AS VARCHAR), ''), '钻石') > 0
                      )
                ) raw_p
                WHERE raw_p.pay_amt > 0.0
            ) base
            GROUP BY GROUPING SETS
            (
                (),
                (base.is_push),
                (base.is_push, base.push_cat, base.product_name, base.unit_price)
            )
        ) g
    ) w
    CROSS JOIN
    (
        SELECT
            COUNT(*) AS new_users,
            CONCAT(CAST(MIN(create_date) AS VARCHAR), ' ~ ', CAST(MAX(create_date) AS VARCHAR)) AS sample_range
        FROM
        (
            SELECT
                CAST("#account_id" AS VARCHAR) AS account_id,
                MIN(DATE("create_role_time")) AS create_date
            FROM ta.v_user_41
            WHERE "domain" = 'release'
              AND "#account_id" IS NOT NULL
              AND "create_role_time" IS NOT NULL
              AND DATE("create_role_time") BETWEEN DATE '2026-11-01' AND DATE '2026-11-30'
              AND DATE_ADD('day', 29, DATE("create_role_time")) <= DATE_ADD('day', -1, CURRENT_DATE)
            GROUP BY CAST("#account_id" AS VARCHAR)
        ) xf_u
    ) u
    WHERE w.is_game_total = 0
      AND w.is_push = 1
) t
ORDER BY
    t.game_sort ASC,
    t.row_sort ASC,
    t.sort_amt DESC,
    t."推送分类" ASC,
    t."礼包名称" ASC,
    t."单价" ASC;
