
WITH

/* 1. 解析活动天数参数 */
activity_param AS (
    SELECT
        coalesce(
            try_cast(
                regexp_extract(
                    '${Selector:selector2}',
                    '(?i)between *([0-9]+) *and *([0-9]+)',
                    1
                ) AS bigint
            ),
            try_cast(
                regexp_extract(
                    '${Selector:selector2}',
                    '(?i)>= *([0-9]+)',
                    1
                ) AS bigint
            )
        ) AS "活动开始天数",

        try_cast(
            regexp_extract(
                '${Selector:selector2}',
                '(?i)between *([0-9]+) *and *([0-9]+)',
                2
            ) AS bigint
        ) AS "活动结束天数"
),

/* 2. 统计日期范围 */
stats_period AS (
    SELECT
        min(cast("$part_date" AS date))
            AS "统计开始日期",

        max(cast("$part_date" AS date))
            AS "统计结束日期"

    FROM ta.v_event_41

    WHERE ${PartDate:date2}
),

/* 3. 对应新增日期范围 */
cohort_period AS (
    SELECT
        CASE
            WHEN ap."活动结束天数" IS NULL
                THEN NULL
            ELSE date_add(
                'day',
                1 - ap."活动结束天数",
                sp."统计开始日期"
            )
        END AS "对应新增开始日期",

        date_add(
            'day',
            1 - ap."活动开始天数",
            sp."统计结束日期"
        ) AS "对应新增结束日期"

    FROM activity_param ap
    CROSS JOIN stats_period sp
),

/* 4. 正式服角色基础资料 */
user_base AS (
    SELECT
        cast("#account_id" AS varchar)
            AS "#account_id",

        try_cast(
            "create_role_time" AS timestamp
        ) AS "创角时间",

        date("server_open_time")
            AS "开服日期"

    FROM ta.v_user_41

    WHERE "domain" = 'release'
      AND "#account_id" IS NOT NULL
),

/* 5. 每个角色的活动时间窗口 */
user_activity_window AS (
    SELECT
        u."#account_id",
        u."创角时间",
        u."开服日期",

        cast(
            date_add(
                'day',
                ap."活动开始天数" - 1,
                u."开服日期"
            ) AS timestamp
        ) AS "活动开始时间",

        CASE
            WHEN ap."活动结束天数" IS NULL
                THEN cast(
                    date_add(
                        'day',
                        1,
                        sp."统计结束日期"
                    ) AS timestamp
                )
            ELSE cast(
                date_add(
                    'day',
                    ap."活动结束天数",
                    u."开服日期"
                ) AS timestamp
            )
        END AS "活动结束时间"

    FROM user_base u
    CROSS JOIN activity_param ap
    CROSS JOIN stats_period sp

    WHERE u."开服日期" IS NOT NULL
),

/* 6. 读取活动开始前VIP变更记录 */
vip_before_activity AS (
    SELECT
        w."#account_id",
        w."活动开始时间",

        max(
            try_cast(
                v."after" AS bigint
            )
        ) AS "活动开始前VIP等级"

    FROM user_activity_window w

    LEFT JOIN ta.v_event_41 v
        ON cast(
            v."#account_id" AS varchar
        ) = w."#account_id"

       AND v."$part_event" = 'vip_change_log'
       AND v."domain" = 'release'

       AND v."#event_time"
            < w."活动开始时间"

       AND v."$part_date" BETWEEN
            cast(w."开服日期" AS varchar)
            AND cast(
                date_add(
                    'day',
                    -1,
                    date(w."活动开始时间")
                ) AS varchar
            )

    GROUP BY
        1, 2
),

/* 7. 所有玩家统一的活动前VIP分层 */
user_vip_segment AS (
    SELECT
        w."#account_id",
        w."创角时间",
        w."开服日期",
        w."活动开始时间",
        w."活动结束时间",

        CASE
            WHEN coalesce(
                v."活动开始前VIP等级", 0
            ) BETWEEN 0 AND 3
                THEN 'a.V0-V3'

            WHEN coalesce(
                v."活动开始前VIP等级", 0
            ) BETWEEN 4 AND 6
                THEN 'b.V4-V6'

            WHEN coalesce(
                v."活动开始前VIP等级", 0
            ) BETWEEN 7 AND 9
                THEN 'c.V7-V9'

            ELSE 'd.V10+'
        END AS "VIP层级（活动开始前）",

        CASE
            WHEN coalesce(
                v."活动开始前VIP等级", 0
            ) BETWEEN 0 AND 3 THEN 1

            WHEN coalesce(
                v."活动开始前VIP等级", 0
            ) BETWEEN 4 AND 6 THEN 2

            WHEN coalesce(
                v."活动开始前VIP等级", 0
            ) BETWEEN 7 AND 9 THEN 3

            ELSE 4
        END AS "分层排序"

    FROM user_activity_window w

    LEFT JOIN vip_before_activity v
        ON w."#account_id" = v."#account_id"
       AND w."活动开始时间" = v."活动开始时间"
),

/* 8. 活动期登录角色 */
active_user AS (
    SELECT DISTINCT
        s."#account_id",
        s."VIP层级（活动开始前）",
        s."分层排序",
        s."活动开始时间",
        s."活动结束时间"

    FROM ta.v_event_41 e

    INNER JOIN user_vip_segment s
        ON cast(
            e."#account_id" AS varchar
        ) = s."#account_id"

    WHERE ${PartDate:date2}

      AND e."domain" = 'release'
      AND e."$part_event" = 'in_out_log'
      AND e."#account_id" IS NOT NULL

      AND (
          date_diff(
              'day',
              s."开服日期",
              date(e."#event_time")
          ) + 1
      ) ${Selector:selector2}
),

/* 9. 活动活跃人数，独立计算 */
active_stats AS (
    SELECT
        "VIP层级（活动开始前）",

        count(DISTINCT "#account_id")
            AS "层内活动活跃人数"

    FROM active_user

    GROUP BY 1
),

total_active_stats AS (
    SELECT
        count(DISTINCT "#account_id")
            AS "总活动活跃人数"

    FROM active_user
),

/* 10. 礼包商品配置 */
product_cfg AS (
    SELECT
        try_cast(
            "product_id" AS bigint
        ) AS "product_id",

        cast(
            "product_name" AS varchar
        ) AS "礼包名",

        max(
            cast(
                "product_type_two" AS varchar
            )
        ) AS "礼包类型",

        max(
            try_cast(
                "price" AS double
            )
        ) AS "商品价格"

    FROM ta_ext.product_id_name_41

    WHERE "product_id" IS NOT NULL
      AND "product_name" IS NOT NULL

    GROUP BY
        1, 2

    HAVING regexp_like(
        coalesce(
            max(
                cast(
                    "product_type_two" AS varchar
                )
            ),
            ''
        ),
        '${Selector:selector1}'
    )
),

/* 11. 原始有效礼包付费事件 */
pay_event AS (
    SELECT
        cast(
            e."#account_id" AS varchar
        ) AS "#account_id",

        e."#event_time",

        p."礼包类型",
        p."礼包名",
        p."商品价格",

        (
            coalesce(
                try_cast(
                    e."payment" AS double
                ),
                0
            )
            +
            coalesce(
                try_cast(
                    e."token_payment" AS double
                ),
                0
            )
        ) / 100.0000 AS "单笔付费金额"

    FROM ta.v_event_41 e

    INNER JOIN product_cfg p
        ON try_cast(
            e."product_id" AS bigint
        ) = p."product_id"

       AND cast(
            e."product_name" AS varchar
       ) = p."礼包名"

    WHERE ${PartDate:date2}

      AND e."domain" = 'release'
      AND e."$part_event" = 'pay_log'
      AND e."#account_id" IS NOT NULL

      AND (
          coalesce(
              try_cast(
                  e."payment" AS double
              ),
              0
          ) > 0

          OR

          coalesce(
              try_cast(
                  e."token_payment" AS double
              ),
              0
          ) > 0
      )
),

/* 12. 活动期间的礼包购买事件 */
activity_pay AS (
    SELECT
        a."#account_id",
        a."VIP层级（活动开始前）",
        a."分层排序",

        p."礼包类型",
        p."礼包名",
        p."商品价格",
        p."单笔付费金额"

    FROM active_user a

    INNER JOIN pay_event p
        ON p."#account_id" = a."#account_id"

       AND p."#event_time"
            >= a."活动开始时间"

       AND p."#event_time"
            < a."活动结束时间"
),

/* 13. 原有活动礼包指标及汇总 */
activity_package_stats AS (
    SELECT
        CASE
            WHEN grouping(
                r."VIP层级（活动开始前）"
            ) = 1
                THEN '汇总'
            ELSE r."VIP层级（活动开始前）"
        END AS "VIP层级（活动开始前）",

        CASE
            WHEN grouping(
                r."VIP层级（活动开始前）"
            ) = 1
                THEN 0
            ELSE max(r."分层排序")
        END AS "分层排序",

        r."礼包类型",
        r."礼包名",
        r."商品价格",

        count(
            DISTINCT r."#account_id"
        ) AS "付费人数",

        count(*) AS "购买次数",

        sum(
            r."单笔付费金额"
        ) AS "付费金额"

    FROM activity_pay r

    GROUP BY GROUPING SETS (
        (
            r."VIP层级（活动开始前）",
            r."礼包类型",
            r."礼包名",
            r."商品价格"
        ),
        (
            r."礼包类型",
            r."礼包名",
            r."商品价格"
        )
    )
),

/* 14. 对应新增区间的全部新增角色 */
cohort_user AS (
    SELECT DISTINCT
        u."#account_id",
        u."创角时间",

        CASE
            WHEN cp."对应新增开始日期" IS NULL
                THEN date(u."创角时间")
            ELSE cp."对应新增开始日期"
        END AS "对应新增开始日期",

        cp."对应新增结束日期"

    FROM user_base u

    CROSS JOIN cohort_period cp

    WHERE u."创角时间" IS NOT NULL

      AND date(u."创角时间")
            <= cp."对应新增结束日期"

      AND (
          cp."对应新增开始日期" IS NULL

          OR date(u."创角时间")
                >= cp."对应新增开始日期"
      )
),

/* 15. 新增区间总人数，分母保持全体新增 */
new_stats AS (
    SELECT
        min(
            "对应新增开始日期"
        ) AS "对应新增开始日期",

        max(
            "对应新增结束日期"
        ) AS "对应新增结束日期",

        count(
            DISTINCT "#account_id"
        ) AS "对应区间新增人数"

    FROM cohort_user
),

/*
16. 新增玩家对应活动前VIP分层

重要：
这里不要求玩家在活动期间活跃，
也不要求玩家在活动期购买礼包。
所有符合新增区间的角色均按照
相同活动前VIP口径归入四个层级。
*/
cohort_user_vip AS (
    SELECT
        c."#account_id",
        c."创角时间",
        s."VIP层级（活动开始前）",
        s."分层排序"

    FROM cohort_user c

    LEFT JOIN user_vip_segment s
        ON c."#account_id" = s."#account_id"
),

/*
17. 对应新增玩家生命周期礼包收入

注意：
按创角时间起算生命周期天数，
而不是按活动开始时间计算。

因此与原package_ltv的时间口径保持一致。
*/
cohort_package_pay AS (
    SELECT
        c."#account_id",
        c."VIP层级（活动开始前）",
        c."分层排序",

        p."礼包类型",
        p."礼包名",
        p."商品价格",
        p."单笔付费金额"

    FROM cohort_user_vip c

    INNER JOIN pay_event p
        ON p."#account_id" = c."#account_id"

       AND p."#event_time"
            >= c."创角时间"

       AND (
           date_diff(
               'day',
               date(c."创角时间"),
               date(p."#event_time")
           ) + 1
       ) ${Selector:selector2}
),

/*
18. VIP分层礼包收入及汇总收入

四层完整互斥时：
汇总礼包收入 = 四个VIP层级礼包收入之和
*/
package_ltv AS (
    SELECT
        CASE
            WHEN grouping(
                "VIP层级（活动开始前）"
            ) = 1
                THEN '汇总'
            ELSE "VIP层级（活动开始前）"
        END AS "VIP层级（活动开始前）",

        "礼包类型",
        "礼包名",
        "商品价格",

        sum(
            "单笔付费金额"
        ) AS "对应区间礼包付费金额"

    FROM cohort_package_pay

    GROUP BY GROUPING SETS (
        (
            "VIP层级（活动开始前）",
            "礼包类型",
            "礼包名",
            "商品价格"
        ),
        (
            "礼包类型",
            "礼包名",
            "商品价格"
        )
    )
),

/*
19. 合并活动购买礼包维度和LTV礼包维度

使用UNION去重，确保：
即使某VIP层级没有活动期购买，
但有对应新增区间生命周期礼包收入，
也能显示该层的LTV贡献。
*/
result_keys AS (
    SELECT
        "VIP层级（活动开始前）",
        "礼包类型",
        "礼包名",
        "商品价格"
    FROM activity_package_stats

    UNION

    SELECT
        "VIP层级（活动开始前）",
        "礼包类型",
        "礼包名",
        "商品价格"
    FROM package_ltv
),

/* 20. 组合所有指标 */
result_base AS (
    SELECT
        k."VIP层级（活动开始前）",

        CASE
            WHEN k."VIP层级（活动开始前）" = '汇总'
                THEN 0
            WHEN k."VIP层级（活动开始前）" = 'a.V0-V3'
                THEN 1
            WHEN k."VIP层级（活动开始前）" = 'b.V4-V6'
                THEN 2
            WHEN k."VIP层级（活动开始前）" = 'c.V7-V9'
                THEN 3
            ELSE 4
        END AS "分层排序",

        k."礼包类型",
        k."礼包名",
        k."商品价格",

        CASE
            WHEN k."VIP层级（活动开始前）" = '汇总'
                THEN tas."总活动活跃人数"
            ELSE coalesce(
                ast."层内活动活跃人数",
                0
            )
        END AS "活动活跃人数",

        ns."对应新增开始日期",
        ns."对应新增结束日期",
        ns."对应区间新增人数",

        coalesce(
            pl."对应区间礼包付费金额",
            0
        ) AS "对应区间礼包付费金额",

        coalesce(
            q."付费人数",
            0
        ) AS "付费人数",

        coalesce(
            q."购买次数",
            0
        ) AS "购买次数",

        coalesce(
            q."付费金额",
            0
        ) AS "付费金额"

    FROM result_keys k

    CROSS JOIN new_stats ns
    CROSS JOIN total_active_stats tas

    LEFT JOIN active_stats ast
        ON k."VIP层级（活动开始前）"
            = ast."VIP层级（活动开始前）"

    LEFT JOIN activity_package_stats q
        ON k."VIP层级（活动开始前）"
            = q."VIP层级（活动开始前）"

       AND k."礼包类型"
            IS NOT DISTINCT FROM q."礼包类型"

       AND k."礼包名"
            IS NOT DISTINCT FROM q."礼包名"

       AND k."商品价格"
            IS NOT DISTINCT FROM q."商品价格"

    LEFT JOIN package_ltv pl
        ON k."VIP层级（活动开始前）"
            = pl."VIP层级（活动开始前）"

       AND k."礼包类型"
            IS NOT DISTINCT FROM pl."礼包类型"

       AND k."礼包名"
            IS NOT DISTINCT FROM pl."礼包名"

       AND k."商品价格"
            IS NOT DISTINCT FROM pl."商品价格"
)

/* 21. 最终输出：保留原有全部指标 */
SELECT
    row_number() OVER (
        ORDER BY
            q."分层排序",
            q."礼包类型",
            q."商品价格",
            q."礼包名"
    ) AS "序号",

    q."VIP层级（活动开始前）",
    q."礼包类型",
    q."礼包名",
    q."商品价格",
    q."活动活跃人数",

    q."对应新增开始日期",
    q."对应新增结束日期",
    q."对应区间新增人数",

    round(
        q."对应区间礼包付费金额" * 1.0000
        / nullif(
            q."对应区间新增人数",
            0
        ),
        4
    ) AS "对应区间礼包LTV贡献",

    q."付费人数",

    round(
        q."付费人数" * 1.0000
        / nullif(
            q."活动活跃人数",
            0
        ),
        4
    ) AS "活跃购买率",

    q."购买次数",

    round(
        q."购买次数" * 1.0000
        / nullif(
            q."付费人数",
            0
        ),
        2
    ) AS "人均购买次数",

    round(
        q."付费金额",
        2
    ) AS "付费金额",

    round(
        q."付费金额" * 1.0000
        / nullif(
            sum(
                q."付费金额"
            ) OVER (
                PARTITION BY
                    q."VIP层级（活动开始前）",
                    q."礼包类型"
            ),
            0
        ),
        4
    ) AS "付费金额占比（层内）",

    round(
        q."付费金额" * 1.0000
        / nullif(
            q."付费人数",
            0
        ),
        2
    ) AS "人均付费金额"

FROM result_base q

ORDER BY
    q."分层排序",
    q."礼包类型",
    q."商品价格",
    q."礼包名"
