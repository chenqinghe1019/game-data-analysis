
WITH
-- 1. 全服主线战斗
battle_base AS (
    SELECT
        CAST(e."#account_id" AS VARCHAR) AS role_id,
        TRY_CAST(e."region_id" AS BIGINT) AS server_id,
        TRY_CAST(e."#user_id" AS BIGINT) AS user_id,
        CAST(e."#event_time" AS TIMESTAMP) AS battle_time,
        CAST(e."$part_date" AS DATE) AS battle_date,
        TRY_CAST(e."map_id" AS BIGINT) AS map_id,
        CAST(e."battle_uid" AS VARCHAR) AS battle_uid,

        REDUCE(
            e."battle_array",
            CAST(0 AS DOUBLE),
            (s, x) -> s + COALESCE(
                TRY_CAST(x.value AS DOUBLE), 0
            ),
            s -> s
        ) AS total_damage

    FROM ta.v_event_41 e
    WHERE e."$part_event" = 'battle_check'
      AND e.${PartDate:date}
      AND COALESCE(
            CAST(e."domain" AS VARCHAR),
            'release'
          ) = 'release'
      AND TRY_CAST(e."battle_type" AS INTEGER) = 1
      AND TRY_CAST(e."map_id" AS BIGINT) > 0
      AND e."#account_id" IS NOT NULL
      AND e."battle_array" IS NOT NULL
      AND CARDINALITY(e."battle_array") > 0
),

-- 2. 相同battle_uid重复上报取最新记录
battle_dedup AS (
    SELECT *
    FROM (
        SELECT
            b.*,
            ROW_NUMBER() OVER (
                PARTITION BY
                    role_id,
                    server_id,
                    map_id,
                    COALESCE(
                        battle_uid,
                        CAST(battle_time AS VARCHAR)
                    )
                ORDER BY battle_time DESC
            ) AS rn
        FROM battle_base b
    ) t
    WHERE rn = 1
      AND total_damage >= 0
),

-- 3. 用户ID补充映射
user_map AS (
    SELECT
        CAST("#account_id" AS VARCHAR) AS role_id,
        MAX(TRY_CAST("#user_id" AS BIGINT)) AS user_id
    FROM ta.v_user_41
    WHERE "#account_id" IS NOT NULL
    GROUP BY 1
),

-- 4. 历史VIP标签
vip_history AS (
    SELECT
        TRY_CAST("#long_id" AS BIGINT) AS user_id,
        TRY_CAST("$tag_date" AS INTEGER) AS tag_date,
        MAX(
            TRY_CAST(tag_value_num AS INTEGER)
        ) AS vip_level
    FROM ta.history_tag_41
    WHERE cluster_name = 'vip_level_today'
    GROUP BY 1, 2
),

-- 5. 匹配战斗当天VIP，并划分VIP层
battle_vip AS (
    SELECT
        b.role_id,
        b.server_id,
        b.battle_time,
        b.battle_date,
        b.map_id,
        b.battle_uid,
        b.total_damage,

        COALESCE(v.vip_level, 0) AS vip_level,

        CASE
            WHEN COALESCE(v.vip_level, 0) = 0
                THEN 'VIP0'
            WHEN COALESCE(v.vip_level, 0) = 1
                THEN 'VIP1'
            WHEN COALESCE(v.vip_level, 0) BETWEEN 2 AND 3
                THEN 'VIP2-3'
            ELSE 'VIP4+'
        END AS vip_group

    FROM battle_dedup b

    LEFT JOIN user_map u
        ON b.role_id = u.role_id

    LEFT JOIN vip_history v
        ON COALESCE(b.user_id, u.user_id) = v.user_id
       AND v.tag_date = TRY_CAST(
            DATE_FORMAT(b.battle_date, '%Y%m%d')
            AS INTEGER
       )
),

-- 6. 全服同关卡P99（回退基准）
map_stats AS (
    SELECT
        map_id,
        COUNT(*) AS sample_count,
        APPROX_PERCENTILE(
            total_damage, 0.99
        ) AS p99_damage
    FROM battle_vip
    GROUP BY map_id
),

-- 7. 同关卡、同VIP层P99
vip_stats AS (
    SELECT
        map_id,
        vip_group,
        COUNT(*) AS sample_count,
        APPROX_PERCENTILE(
            total_damage, 0.99
        ) AS p99_damage
    FROM battle_vip
    GROUP BY map_id, vip_group
),

-- 8. 匹配动态基准
battle_scored AS (
    SELECT
        b.*,

        CASE
            WHEN v.sample_count >= 1000
             AND v.p99_damage > 0
                THEN v.p99_damage
            ELSE m.p99_damage
        END AS p99_reference,

        CASE
            WHEN v.sample_count >= 1000
             AND v.p99_damage > 0
                THEN v.sample_count
            ELSE m.sample_count
        END AS reference_sample_count,

        CASE
            WHEN v.sample_count >= 1000
             AND v.p99_damage > 0
                THEN '同关卡同VIP'
            ELSE '同关卡全服'
        END AS reference_type

    FROM battle_vip b

    LEFT JOIN map_stats m
        ON b.map_id = m.map_id

    LEFT JOIN vip_stats v
        ON b.map_id = v.map_id
       AND b.vip_group = v.vip_group
),

-- 9. 计算伤害倍率
battle_ratio AS (
    SELECT
        s.*,
        s.total_damage
            / NULLIF(s.p99_reference, 0)
            AS damage_ratio
    FROM battle_scored s
),

-- 10. 玩家跨关卡异常统计
player_repeat AS (
    SELECT
        role_id,

        COUNT(
            DISTINCT CASE
                WHEN damage_ratio > 5
                THEN map_id
            END
        ) AS abnormal_map_count,

        COUNT_IF(
            damage_ratio > 5
        ) AS abnormal_battle_count

    FROM battle_ratio
    GROUP BY role_id
),

-- 11. 风险等级判断
risk_detail AS (
    SELECT
        b.*,
        COALESCE(p.abnormal_map_count, 0)
            AS abnormal_map_count,

        COALESCE(p.abnormal_battle_count, 0)
            AS abnormal_battle_count,

        CASE
            WHEN b.damage_ratio > 20
                THEN 'S1_极高风险'

            WHEN b.damage_ratio > 10
                THEN 'S2_高风险'

            WHEN b.damage_ratio > 5
             AND p.abnormal_map_count >= 2
                THEN 'S3_多关卡异常'

            WHEN b.damage_ratio > 5
                THEN 'S4_观察'

            ELSE '正常'
        END AS risk_level

    FROM battle_ratio b

    LEFT JOIN player_repeat p
        ON b.role_id = p.role_id
)

-- 12. 输出异常战斗明细
SELECT
    role_id AS "角色ID",
    server_id AS "服务器ID",
    vip_level AS "战斗当天VIP",
    vip_group AS "VIP分层",

    battle_time AS "战斗时间",
    map_id AS "主线关卡ID",
    battle_uid AS "battle_uid",

    ROUND(total_damage, 2) AS "整场总伤害",

    ROUND(p99_reference, 2) AS "关卡P99基准",

    ROUND(damage_ratio, 2) AS "伤害/P99倍率",

    reference_type AS "基准来源",
    reference_sample_count AS "基准样本数",

    abnormal_map_count AS "超5倍关卡数",
    abnormal_battle_count AS "超5倍战斗数",

    risk_level AS "伤害异常等级"

FROM risk_detail

WHERE risk_level <> '正常'

ORDER BY
    damage_ratio DESC,
    battle_time DESC;
