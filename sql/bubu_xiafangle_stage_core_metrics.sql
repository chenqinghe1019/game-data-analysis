WITH

-- 0. 参数：观察新增后天数，默认前7天
params AS (
    SELECT
        GREATEST(
            COALESCE(
                TRY_CAST(NULLIF('${Number:number}', '') AS BIGINT),
                7
            ),
            1
        ) AS max_days
),

-- 1. 获取新增日期筛选范围
date_range AS (
    SELECT
        MIN(DATE("$part_date")) AS start_date,
        MAX(DATE("$part_date")) AS end_date
    FROM ta.v_event_41
    WHERE ${PartDate:date}
      AND "$part_event" = 'in_out_log'
      AND "domain" = 'release'
),

-- 2. 两个项目的角色信息
user_raw AS (
    -- 步步
    SELECT
        '步步' AS project,
        CAST("#account_id" AS VARCHAR) AS account_id,
        CAST(FROM_UNIXTIME(TRY_CAST("create_role_time" AS DOUBLE)) AS TIMESTAMP) AS create_time
    FROM ta.v_user_22
    WHERE "domain" = 'release'
      AND "#account_id" IS NOT NULL
      AND "create_role_time" IS NOT NULL

    UNION ALL

    -- 下方了
    SELECT
        '下方了' AS project,
        CAST("#account_id" AS VARCHAR) AS account_id,
        CAST("create_role_time" AS TIMESTAMP) AS create_time
    FROM ta.v_user_41
    WHERE "domain" = 'release'
      AND "#account_id" IS NOT NULL
      AND "create_role_time" IS NOT NULL
),

-- 3. 角色首次创角时间
user_base AS (
    SELECT
        project,
        account_id,
        MIN(create_time) AS create_time,
        DATE(MIN(create_time)) AS create_date
    FROM user_raw
    WHERE create_time IS NOT NULL
    GROUP BY 1, 2
),

-- 4. 筛选新增角色
cohort AS (
    SELECT
        u.project,
        u.account_id,
        u.create_time,
        u.create_date
    FROM user_base u
    CROSS JOIN date_range d
    WHERE u.create_date BETWEEN d.start_date AND d.end_date
),

-- 5. 各项目事件扫描范围
event_bounds AS (
    SELECT
        c.project,
        CAST(MIN(c.create_date) AS VARCHAR) AS min_date,
        CAST(
            LEAST(
                DATE_ADD('day', p.max_days - 1, MAX(c.create_date)),
                DATE_ADD('day', -1, CURRENT_DATE)
            ) AS VARCHAR
        ) AS max_date,
        p.max_days
    FROM cohort c
    CROSS JOIN params p
    GROUP BY 1, p.max_days
),

-- 6. 步步战斗及付费事件
bubu_events AS (
    SELECT
        c.project,
        c.account_id,
        DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 AS days,
        e."#event_time" AS event_time,
        CASE
            WHEN e."$part_event" = 'battle_log' THEN 'battle_start'
            WHEN e."$part_event" = 'battle_result' THEN 'battle_result'
            ELSE 'pay_log'
        END AS event_name,
        NULLIF(TRIM(CAST(e."battle_uid" AS VARCHAR)), '') AS battle_uid,
        TRY_CAST(e."map_id" AS BIGINT) AS map_id,
        TRY_CAST(e."battle_result" AS BIGINT) AS battle_result,
        TRY_CAST(e."battle_time" AS DOUBLE) AS battle_duration,
        TRY_CAST(e."payment" AS DOUBLE) / 100.0000 AS payment
    FROM ta.v_event_22 e
    INNER JOIN cohort c
        ON c.project = '步步'
       AND CAST(e."#account_id" AS VARCHAR) = c.account_id
    INNER JOIN event_bounds b
        ON b.project = c.project
    WHERE e."domain" = 'release'
      AND e."$part_date" BETWEEN b.min_date AND b.max_date
      AND e."#event_time" >= c.create_time
      AND DATE(e."#event_time") BETWEEN c.create_date AND DATE_ADD('day', b.max_days - 1, c.create_date)
      AND DATE(e."#event_time") < CURRENT_DATE
      AND (
          e."$part_event" = 'pay_log'
          OR (
              e."$part_event" IN ('battle_log', 'battle_result')
              AND CAST(e."battle_type" AS VARCHAR) IN ('1', 'BattleSection')
              AND TRY_CAST(e."map_id" AS BIGINT) > 101
          )
      )
),

-- 7. 下方了战斗及付费事件
xiafangle_events AS (
    SELECT
        c.project,
        c.account_id,
        DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 AS days,
        e."#event_time" AS event_time,
        CASE
            WHEN e."$part_event" = 'battle_star' THEN 'battle_start'
            WHEN e."$part_event" = 'battle_result' THEN 'battle_result'
            ELSE 'pay_log'
        END AS event_name,
        NULLIF(TRIM(CAST(e."battle_uid" AS VARCHAR)), '') AS battle_uid,
        TRY_CAST(e."map_id" AS BIGINT) AS map_id,
        TRY_CAST(e."battle_result" AS BIGINT) AS battle_result,
        TRY_CAST(e."duration" AS DOUBLE) AS battle_duration,
        TRY_CAST(e."payment" AS DOUBLE) / 100.0000 AS payment
    FROM ta.v_event_41 e
    INNER JOIN cohort c
        ON c.project = '下方了'
       AND CAST(e."#account_id" AS VARCHAR) = c.account_id
    INNER JOIN event_bounds b
        ON b.project = c.project
    WHERE e."domain" = 'release'
      AND e."$part_date" BETWEEN b.min_date AND b.max_date
      AND e."#event_time" >= c.create_time
      AND DATE(e."#event_time") BETWEEN c.create_date AND DATE_ADD('day', b.max_days - 1, c.create_date)
      AND DATE(e."#event_time") < CURRENT_DATE
      AND (
          e."$part_event" = 'pay_log'
          OR (
              e."$part_event" IN ('battle_star', 'battle_result')
              AND TRY_CAST(e."battle_type" AS BIGINT) = 1
              AND TRY_CAST(e."map_id" AS BIGINT) IS NOT NULL
          )
      )
),

-- 8. 合并两个项目的事件
event_base AS (
    SELECT * FROM bubu_events
    UNION ALL
    SELECT * FROM xiafangle_events
),

-- 9. 每日现金付费金额
pay_daily AS (
    SELECT
        project,
        account_id,
        days,
        SUM(payment) AS daily_payment
    FROM event_base
    WHERE event_name = 'pay_log'
      AND payment > 0
    GROUP BY 1, 2, 3
),

-- 10. 展开每个角色的观察天数
user_days AS (
    SELECT
        c.project,
        c.account_id,
        t.days
    FROM cohort c
    CROSS JOIN params p
    CROSS JOIN UNNEST(SEQUENCE(1, p.max_days)) AS t(days)
    WHERE DATE_ADD('day', t.days - 1, c.create_date) < CURRENT_DATE
),

-- 11. 截至新增第N天的累计付费
pay_cum AS (
    SELECT
        u.project,
        u.account_id,
        u.days,
        SUM(COALESCE(p.daily_payment, 0)) OVER (
            PARTITION BY u.project, u.account_id
            ORDER BY u.days
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_payment
    FROM user_days u
    LEFT JOIN pay_daily p
        ON u.project = p.project
       AND u.account_id = p.account_id
       AND u.days = p.days
),

-- 12. 动态累计付费分层
user_layer AS (
    SELECT
        project,
        account_id,
        days,
        CASE
            WHEN cumulative_payment = 0 THEN 'a_free'
            WHEN cumulative_payment <= 6 THEN 'b_(0,6]'
            WHEN cumulative_payment <= 30 THEN 'c_(6,30]'
            WHEN cumulative_payment <= 100 THEN 'd_(30,100]'
            WHEN cumulative_payment <= 300 THEN 'e_(100,300]'
            WHEN cumulative_payment <= 500 THEN 'f_(300,500]'
            WHEN cumulative_payment <= 1000 THEN 'g_(500,1000]'
            ELSE 'h_(1000,+)'
        END AS payment_layer
    FROM pay_cum
),

-- 13. 主线战斗事件
battle_events AS (
    SELECT
        project,
        account_id,
        days,
        event_time,
        event_name,
        battle_uid,
        map_id,
        battle_result,
        battle_duration
    FROM event_base
    WHERE event_name IN ('battle_start', 'battle_result')
      AND battle_uid IS NOT NULL
      AND map_id IS NOT NULL
),

-- 14. 按单场战斗去重（战斗开始或结算任一存在即计为一次挑战）
battle_unique AS (
    SELECT
        project,
        account_id,
        map_id,
        battle_uid,
        MIN(days) AS challenge_day,
        COALESCE(
            MIN(IF(event_name = 'battle_start', event_time, NULL)),
            MIN(event_time)
        ) AS challenge_time,
        MAX_BY(days, event_time) FILTER (WHERE event_name = 'battle_result') AS result_day,
        MAX_BY(battle_result, event_time) FILTER (WHERE event_name = 'battle_result') AS battle_result,
        MAX_BY(battle_duration, event_time) FILTER (WHERE event_name = 'battle_result') AS battle_duration
    FROM battle_events
    GROUP BY 1, 2, 3, 4
),

-- 15. 统一两个项目的战斗结果（区分正常通关 win / 跳关 skip / 其他 other）
battle_normalized AS (
    SELECT
        project,
        account_id,
        map_id,
        battle_uid,
        challenge_day,
        challenge_time,
        result_day,
        battle_duration,
        CASE
            -- 步步：2为跳关
            WHEN project = '步步' AND battle_result = 2 THEN 'skip'
            -- 下方了：2为跳关，或胜利且时长为0
            WHEN project = '下方了'
                 AND (battle_result = 2 OR (battle_result = 1 AND battle_duration = 0)) THEN 'skip'
            -- 正常通关
            WHEN battle_result = 1 THEN 'win'
            ELSE 'other'
        END AS result_type
    FROM battle_unique
),

-- 16. 标记每个角色在每关的首次挑战
battle_rank AS (
    SELECT
        project,
        account_id,
        map_id,
        battle_uid,
        challenge_day,
        result_day,
        battle_duration,
        result_type,
        ROW_NUMBER() OVER (
            PARTITION BY project, account_id, map_id
            ORDER BY challenge_time, battle_uid
        ) AS challenge_rank
    FROM battle_normalized
),

-- 17. 截至新增第N天的角色累计关卡表现（仅保留核心指标所需分子分母）
user_stage AS (
    SELECT
        l.project,
        l.account_id,
        l.days,
        l.payment_layer,
        b.map_id,
        COUNT(*) AS challenge_times,
        COUNT_IF(
            b.result_day <= l.days
            AND b.result_type IN ('win', 'skip')
        ) AS pass_times,
        MAX(
            CASE
                WHEN b.challenge_rank = 1
                     AND b.result_day <= l.days
                     AND b.result_type IN ('win', 'skip')
                    THEN 1
                ELSE 0
            END
        ) AS is_first_pass,
        SUM(
            CASE
                WHEN b.result_day <= l.days
                     AND b.result_type = 'win'
                     AND b.battle_duration > 0
                    THEN b.battle_duration
                ELSE 0
            END
        ) AS total_win_duration,
        COUNT_IF(
            b.result_day <= l.days
            AND b.result_type = 'win'
            AND b.battle_duration > 0
        ) AS valid_duration_times
    FROM user_layer l
    INNER JOIN battle_rank b
        ON l.project = b.project
       AND l.account_id = b.account_id
       AND b.challenge_day <= l.days
    GROUP BY 1, 2, 3, 4, 5
),

-- 18. 项目 × 新增天数 × 累计付费分层 × 关卡汇总
stage_summary AS (
    SELECT
        project,
        days,
        COALESCE(payment_layer, '汇总') AS payment_layer,
        map_id,
        COUNT(*) AS challenge_users,
        SUM(is_first_pass) AS first_pass_users,
        COUNT_IF(pass_times > 0) AS pass_users,
        SUM(challenge_times) AS challenge_times,
        SUM(pass_times) AS pass_times,
        SUM(total_win_duration) AS total_win_duration,
        SUM(valid_duration_times) AS valid_duration_times
    FROM user_stage
    GROUP BY GROUPING SETS (
        (project, days, payment_layer, map_id),
        (project, days, map_id)
    )
)

-- 19. 最终输出
SELECT
    project AS "项目",
    days AS "新增第N天",
    payment_layer AS "累计付费分层",
    map_id AS "主线关卡ID",
    challenge_users AS "挑战人数",
    challenge_times AS "挑战次数",
    ROUND(first_pass_users * 1.0000 / NULLIF(challenge_users, 0), 4) AS "首通率",
    ROUND(pass_users * 1.0000 / NULLIF(challenge_users, 0), 4) AS "人数通关率",
    ROUND(pass_times * 1.0000 / NULLIF(challenge_times, 0), 4) AS "次数通关率",
    ROUND(total_win_duration * 1.0000 / NULLIF(valid_duration_times, 0), 2) AS "平均通关时长"
FROM stage_summary
ORDER BY
    days,
    CASE WHEN payment_layer = '汇总' THEN 0 ELSE 1 END,
    payment_layer,
    map_id,
    project;
