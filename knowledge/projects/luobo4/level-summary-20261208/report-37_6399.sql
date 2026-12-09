-- 【按新增天数】萝卜4小游戏-关卡汇总（报表 37_6399）
-- 变更说明（2026-12-08）：
--   在保留原 16 列及全部动态参数（date2/date1/selector3/selector4）基础上，新增 8 列：
--   1. 驻留与次日回流（4列）：关卡驻留率、次日回流人数、次日回流率、驻留流失率
--      - 驻留定义：当日 4 类关卡事件（level_start/level_dead/level_revival/level_result）中最后一条记录对应的关卡。
--      - 次日回流定义：上述驻留用户在次一自然日有 ta_mg_show 上线记录；未成熟日期（次日 >= 今天）输出 NULL。
--   2. 关卡付费（4列）：付费人数、付费率、付费金额、付费ARPU
--      - 订单口径：order_finish 且 pay_amount > 0（元），按用户+订单号去重。
--      - 关卡归因：每笔订单归属到付费前（#event_time <= pay_time）最后一条关卡记录对应的 level_id。
--      - 付费率 = 关卡付费人数 / 关卡进入人数；付费ARPU = 关卡付费金额 / 关卡进入人数。

WITH
-- 1. 全历史首次注册日期
first_reg AS (
    SELECT
        "#user_id",
        MIN("$part_date") AS reg_day
    FROM ta.v_event_37
    WHERE "$part_event" = 'register'
      AND "#user_id" IS NOT NULL
    GROUP BY 1
),

-- 2. 新增日期筛选
reg AS (
    SELECT
        "#user_id",
        reg_day
    FROM (
        SELECT
            "#user_id",
            reg_day,
            reg_day AS "$part_date"
        FROM first_reg
    ) t
    WHERE ${PartDate:date2}
),

-- 3. 用户媒体信息
media_dim AS (
    SELECT
        "#user_id",
        COALESCE(MAX(ad_platform), '自然量') AS media_name
    FROM ta.v_user_37
    GROUP BY 1
),

-- 4. 新增用户基础信息
user_dim AS (
    SELECT
        r."#user_id",
        r.reg_day,
        COALESCE(u.media_name, '自然量') AS media_name
    FROM reg r
    LEFT JOIN media_dim u
        ON r."#user_id" = u."#user_id"
),

-- 5. 获取新增日期集合
reg_dates AS (
    SELECT DISTINCT
        reg_day
    FROM user_dim
    WHERE DATE(reg_day) < CURRENT_DATE
),

-- 6. 生成各新增批次已经成熟的观察日期（新增当天为 D1）
observation_dates AS (
    SELECT
        reg_day,
        CAST(stat_date AS varchar) AS day,
        DATE_DIFF('day', DATE(reg_day), stat_date) + 1 AS new_day,
        CAST(stat_date AS varchar) AS "$part_date"
    FROM reg_dates
    CROSS JOIN UNNEST(
        SEQUENCE(DATE(reg_day), DATE_ADD('day', -1, CURRENT_DATE))
    ) AS t(stat_date)
),

-- 7. 筛选实际观察日期
observation_filtered AS (
    SELECT
        reg_day,
        day,
        new_day
    FROM observation_dates
    WHERE ${PartDate:date1}
),

-- 8. 各新增天数对应的成熟新增玩家
eligible_users AS (
    SELECT
        u."#user_id",
        u.reg_day,
        u.media_name,
        d.day,
        d.new_day
    FROM user_dim u
    INNER JOIN observation_filtered d
        ON u.reg_day = d.reg_day
),

-- 9. 各新增天数及汇总的新增人数
new_users AS (
    SELECT
        new_day,
        GROUPING(new_day) AS is_total,
        COUNT(DISTINCT "#user_id") AS entry_users
    FROM eligible_users
    WHERE ${Selector:selector3}
      AND ${Selector:selector4}
    GROUP BY GROUPING SETS (
        (new_day),
        ()
    )
),

-- 10. 关卡基础事件
event_raw AS (
    SELECT
        "$part_date" AS day,
        "#user_id",
        CAST("#event_time" AS timestamp) AS event_time,
        CAST(level_id AS varchar) AS level_name,
        TRY_CAST(SPLIT_PART(CAST(level_id AS varchar), '.', 1) AS integer) AS level_major,
        COALESCE(TRY_CAST(SPLIT_PART(CAST(level_id AS varchar), '.', 2) AS integer), 0) AS level_minor,
        "$part_event" AS event_name,
        is_win
    FROM ta.v_event_37
    WHERE "$part_event" IN (
        'level_start',
        'level_dead',
        'level_revival',
        'level_result'
    )
      AND ${PartDate:date1}
      AND "$part_date" < CAST(CURRENT_DATE AS varchar)
      AND "#user_id" IS NOT NULL
),

-- 11. 计算关卡事件对应新增天数
level_detail AS (
    SELECT
        e.day,
        e."#user_id",
        e.event_time,
        e.level_name,
        e.level_major,
        e.level_minor,
        e.event_name,
        e.is_win,
        d.reg_day,
        d.media_name,
        DATE_DIFF('day', DATE(d.reg_day), DATE(e.day)) + 1 AS new_day
    FROM event_raw e
    INNER JOIN user_dim d
        ON e."#user_id" = d."#user_id"
    WHERE e.day >= d.reg_day
),

-- 12. 关卡数据筛选
filtered AS (
    SELECT *
    FROM level_detail
    WHERE ${Selector:selector3}
      AND ${Selector:selector4}
),

-- 13. 按新增天数及关卡聚合
level_agg AS (
    SELECT
        new_day,
        GROUPING(new_day) AS is_total,
        level_name,
        TRY_CAST(SPLIT_PART(level_name, '.', 1) AS integer) AS level_major,
        COALESCE(TRY_CAST(SPLIT_PART(level_name, '.', 2) AS integer), 0) AS level_minor,

        -- 进入次数：只认 level_start
        COUNT_IF(event_name = 'level_start') AS entry_count,

        -- 进入人数：四种事件任意出现
        COUNT(DISTINCT "#user_id") AS entry_users,

        -- 通关人数
        COUNT(
            DISTINCT CASE
                WHEN event_name = 'level_result'
                 AND is_win = true
                THEN "#user_id"
            END
        ) AS pass_users,

        -- 死亡次数
        COUNT_IF(event_name = 'level_dead') AS death_count,

        -- 死亡人数
        COUNT(
            DISTINCT CASE
                WHEN event_name = 'level_dead'
                THEN "#user_id"
            END
        ) AS death_users,

        -- 失败次数
        COUNT_IF(event_name = 'level_result' AND is_win = false) AS fail_count,

        -- 失败人数
        COUNT(
            DISTINCT CASE
                WHEN event_name = 'level_result'
                 AND is_win = false
                THEN "#user_id"
            END
        ) AS fail_users

    FROM filtered
    GROUP BY GROUPING SETS (
        (new_day, level_name),
        (level_name)
    )
),

-- 13b. 当日驻留用户：每人当日最后一条关卡记录对应的关卡
daily_resident AS (
    SELECT
        day,
        new_day,
        "#user_id",
        level_name
    FROM (
        SELECT
            day,
            new_day,
            "#user_id",
            level_name,
            ROW_NUMBER() OVER (
                PARTITION BY day, "#user_id"
                ORDER BY event_time DESC, level_major DESC, level_minor DESC, level_name DESC
            ) AS rn
        FROM filtered
        WHERE level_name IS NOT NULL
    ) t
    WHERE rn = 1
),

-- 13c. 次日上线记录（分区日期前移一天以适配 date1 筛选；不重复施加新老用户筛选）
next_day_online AS (
    SELECT DISTINCT
        "$part_date" AS prev_day,
        "#user_id"
    FROM (
        SELECT
            CAST(DATE_ADD('day', -1, DATE(e."$part_date")) AS varchar) AS "$part_date",
            e."#user_id"
        FROM ta.v_event_37 e
        INNER JOIN user_dim d
            ON e."#user_id" = d."#user_id"
        WHERE e."$part_event" = 'ta_mg_show'
          AND e."#user_id" IS NOT NULL
    ) s
    WHERE ${PartDate:date1}
),

-- 13d. 驻留与次日回流按新增天数及关卡聚合
resident_agg AS (
    SELECT
        r.new_day,
        GROUPING(r.new_day) AS is_total,
        r.level_name,
        COUNT(DISTINCT r."#user_id") AS resident_users,
        COUNT(
            DISTINCT CASE
                WHEN DATE_ADD('day', 1, DATE(r.day)) < CURRENT_DATE
                THEN r."#user_id"
            END
        ) AS mature_resident_users,
        COUNT(
            DISTINCT CASE
                WHEN DATE_ADD('day', 1, DATE(r.day)) < CURRENT_DATE
                 AND n."#user_id" IS NOT NULL
                THEN r."#user_id"
            END
        ) AS return_users,
        MAX(
            CASE
                WHEN DATE_ADD('day', 1, DATE(r.day)) < CURRENT_DATE
                THEN 1
                ELSE 0
            END
        ) AS has_mature_day
    FROM daily_resident r
    LEFT JOIN next_day_online n
        ON r.day = n.prev_day
       AND r."#user_id" = n."#user_id"
    GROUP BY GROUPING SETS (
        (r.new_day, r.level_name),
        (r.level_name)
    )
),

-- 13e. 有效完成订单（按用户+订单号去重）
valid_orders AS (
    SELECT
        day,
        new_day,
        "#user_id",
        order_key,
        pay_amount,
        pay_time,
        reg_day,
        media_name
    FROM (
        SELECT
            e."$part_date" AS day,
            DATE_DIFF('day', DATE(d.reg_day), DATE(e."$part_date")) + 1 AS new_day,
            e."#user_id",
            COALESCE(
                NULLIF(TRIM(CAST(e.order_id AS varchar)), ''),
                CONCAT(
                    '__missing__|',
                    CAST(e."#event_time" AS varchar), '|',
                    COALESCE(CAST(e.product_id AS varchar), ''), '|',
                    CAST(e.pay_amount AS varchar)
                )
            ) AS order_key,
            TRY_CAST(e.pay_amount AS double) AS pay_amount,
            CAST(e."#event_time" AS timestamp) AS pay_time,
            d.reg_day,
            d.media_name,
            ROW_NUMBER() OVER (
                PARTITION BY
                    e."#user_id",
                    COALESCE(
                        NULLIF(TRIM(CAST(e.order_id AS varchar)), ''),
                        CONCAT(
                            '__missing__|',
                            CAST(e."#event_time" AS varchar), '|',
                            COALESCE(CAST(e.product_id AS varchar), ''), '|',
                            CAST(e.pay_amount AS varchar)
                        )
                    )
                ORDER BY CAST(e."#event_time" AS timestamp), TRY_CAST(e.pay_amount AS double)
            ) AS order_rn
        FROM ta.v_event_37 e
        INNER JOIN user_dim d
            ON e."#user_id" = d."#user_id"
        WHERE e."$part_event" = 'order_finish'
          AND ${PartDate:date1}
          AND e."$part_date" < CAST(CURRENT_DATE AS varchar)
          AND e."$part_date" >= d.reg_day
          AND e."#user_id" IS NOT NULL
          AND e."#event_time" IS NOT NULL
          AND TRY_CAST(e.pay_amount AS double) > 0
    ) o
    WHERE order_rn = 1
      AND ${Selector:selector3}
      AND ${Selector:selector4}
),

-- 13f. 付费用户历史关卡记录（用于归因付费前最后关卡）
pay_user_levels AS (
    SELECT
        e."#user_id",
        CAST(e."#event_time" AS timestamp) AS level_time,
        CAST(e.level_id AS varchar) AS level_name,
        TRY_CAST(SPLIT_PART(CAST(e.level_id AS varchar), '.', 1) AS integer) AS level_major,
        COALESCE(TRY_CAST(SPLIT_PART(CAST(e.level_id AS varchar), '.', 2) AS integer), 0) AS level_minor
    FROM ta.v_event_37 e
    INNER JOIN (
        SELECT DISTINCT "#user_id"
        FROM valid_orders
    ) pu
        ON e."#user_id" = pu."#user_id"
    WHERE e."$part_event" IN (
        'level_start',
        'level_dead',
        'level_revival',
        'level_result'
    )
      AND e."#event_time" IS NOT NULL
      AND e.level_id IS NOT NULL
),

-- 13g. 每笔订单归因到付费前最后一条关卡记录
order_with_level AS (
    SELECT
        o.new_day,
        o."#user_id",
        o.order_key,
        o.pay_amount,
        MAX_BY(
            l.level_name,
            ROW(l.level_time, l.level_major, l.level_minor, l.level_name)
        ) AS level_name
    FROM valid_orders o
    LEFT JOIN pay_user_levels l
        ON o."#user_id" = l."#user_id"
       AND l.level_time <= o.pay_time
    GROUP BY
        o.new_day,
        o."#user_id",
        o.order_key,
        o.pay_amount
),

-- 13h. 关卡付费按新增天数及关卡聚合
pay_agg AS (
    SELECT
        new_day,
        GROUPING(new_day) AS is_total,
        level_name,
        COUNT(DISTINCT "#user_id") AS pay_users,
        SUM(pay_amount) AS pay_amount
    FROM order_with_level
    WHERE level_name IS NOT NULL
    GROUP BY GROUPING SETS (
        (new_day, level_name),
        (level_name)
    )
),

-- 14. 合并新增人数基准及关卡数据
base AS (
    SELECT
        new_day,
        is_total,
        '0' AS level_name,
        CAST(0 AS integer) AS level_major,
        CAST(0 AS integer) AS level_minor,
        CAST(NULL AS bigint) AS entry_count,
        entry_users,
        CAST(NULL AS bigint) AS pass_users,
        CAST(NULL AS bigint) AS death_count,
        CAST(NULL AS bigint) AS death_users,
        CAST(NULL AS bigint) AS fail_count,
        CAST(NULL AS bigint) AS fail_users,
        CAST(NULL AS bigint) AS resident_users,
        CAST(NULL AS bigint) AS mature_resident_users,
        CAST(NULL AS bigint) AS return_users,
        CAST(NULL AS integer) AS has_mature_day,
        CAST(NULL AS bigint) AS pay_users,
        CAST(NULL AS double) AS pay_amount
    FROM new_users

    UNION ALL

    SELECT
        l.new_day,
        l.is_total,
        l.level_name,
        l.level_major,
        l.level_minor,
        l.entry_count,
        l.entry_users,
        l.pass_users,
        l.death_count,
        l.death_users,
        l.fail_count,
        l.fail_users,
        COALESCE(r.resident_users, 0) AS resident_users,
        COALESCE(r.mature_resident_users, 0) AS mature_resident_users,
        COALESCE(r.return_users, 0) AS return_users,
        COALESCE(r.has_mature_day, 0) AS has_mature_day,
        COALESCE(p.pay_users, 0) AS pay_users,
        COALESCE(p.pay_amount, 0.0) AS pay_amount
    FROM level_agg l
    LEFT JOIN resident_agg r
        ON l.is_total = r.is_total
       AND l.new_day IS NOT DISTINCT FROM r.new_day
       AND l.level_name = r.level_name
    LEFT JOIN pay_agg p
        ON l.is_total = p.is_total
       AND l.new_day IS NOT DISTINCT FROM p.new_day
       AND l.level_name = p.level_name
),

-- 15. 计算相邻关卡人数及新增人数基准
calc AS (
    SELECT
        *,
        LAG(entry_users) OVER (
            PARTITION BY is_total, new_day
            ORDER BY level_major, level_minor, level_name
        ) AS prev_entry_users,
        LEAD(entry_users) OVER (
            PARTITION BY is_total, new_day
            ORDER BY level_major, level_minor, level_name
        ) AS next_entry_users,
        MAX(
            CASE
                WHEN level_major = 0 AND level_minor = 0
                THEN entry_users
            END
        ) OVER (
            PARTITION BY is_total, new_day
        ) AS new_user_base
    FROM base
)

-- 16. 最终结果
SELECT
    CASE
        WHEN is_total = 1 THEN '汇总'
        ELSE CONCAT('D', CAST(new_day AS varchar))
    END AS "新增天数",

    CONCAT('关卡', level_name) AS "关卡名称",
    new_user_base AS "成熟新增人数",
    entry_count AS "进入次数",
    entry_users AS "进入人数",
    pass_users AS "通关人数",
    death_count AS "死亡次数",
    death_users AS "死亡人数",

    ROUND(1.0 * death_count / NULLIF(death_users, 0), 2) AS "人均死亡次数",
    fail_count AS "失败次数",
    fail_users AS "失败人数",
    ROUND(1.0 * fail_count / NULLIF(fail_users, 0), 2) AS "人均失败次数",

    -- 通关率
    CAST(ROUND(1.0000 * pass_users / NULLIF(entry_users, 0), 4) AS DECIMAL(18,4)) AS "通关率",

    -- 驻留率
    CASE
        WHEN next_entry_users IS NULL THEN NULL
        ELSE CAST(ROUND(1.0000 * (entry_users - next_entry_users) / NULLIF(entry_users, 0), 4) AS DECIMAL(18,4))
    END AS "驻留率",

    -- 相邻关卡转化率
    CAST(ROUND(1.0000 * entry_users / NULLIF(prev_entry_users, 0), 4) AS DECIMAL(18,4)) AS "关卡转化率",

    -- 相对于成熟新增人数的转化率
    CAST(ROUND(1.0000 * entry_users / NULLIF(new_user_base, 0), 4) AS DECIMAL(18,4)) AS "总转化率",

    -- 新增：驻留与次日回流指标
    CAST(ROUND(1.0000 * resident_users / NULLIF(entry_users, 0), 4) AS DECIMAL(18,4)) AS "关卡驻留率",

    CASE
        WHEN has_mature_day = 1 THEN return_users
        ELSE NULL
    END AS "次日回流人数",

    CASE
        WHEN has_mature_day = 1
        THEN CAST(ROUND(1.0000 * return_users / NULLIF(mature_resident_users, 0), 4) AS DECIMAL(18,4))
        ELSE NULL
    END AS "次日回流率",

    CASE
        WHEN has_mature_day = 1 AND mature_resident_users > 0
        THEN CAST(ROUND(1.0000 - 1.0000 * return_users / NULLIF(mature_resident_users, 0), 4) AS DECIMAL(18,4))
        ELSE NULL
    END AS "驻留流失率",

    -- 新增：关卡付费指标
    pay_users AS "付费人数",
    CAST(ROUND(1.0000 * pay_users / NULLIF(entry_users, 0), 4) AS DECIMAL(18,4)) AS "付费率",
    CAST(ROUND(pay_amount, 2) AS DECIMAL(18,2)) AS "付费金额",
    CAST(ROUND(1.0 * pay_amount / NULLIF(entry_users, 0), 2) AS DECIMAL(18,2)) AS "付费ARPU"

FROM calc
WHERE NOT (level_major = 0 AND level_minor = 0)
ORDER BY
    is_total DESC,
    new_day,
    level_major,
    level_minor,
    level_name
