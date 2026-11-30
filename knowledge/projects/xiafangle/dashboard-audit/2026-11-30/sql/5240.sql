
WITH login_season AS (
    SELECT
        CAST("#account_id" AS varchar) AS role_id,
        CAST("$part_date" AS date) AS login_date,

        MAX_BY(
            TRY_CAST("season" AS bigint),
            CAST("#event_time" AS timestamp)
        ) FILTER (
            WHERE TRY_CAST("season" AS bigint) IS NOT NULL
        ) AS season_id

    FROM ta.v_event_41

    WHERE "$part_event" = 'in_out_log'
      AND ${PartDate:date}
      AND COALESCE(
            CAST("domain" AS varchar),
            'release'
          ) = 'release'
      AND "#account_id" IS NOT NULL

    GROUP BY 1, 2
),

raw AS (
    SELECT
        l.season_id,

        CAST(e."#account_id" AS varchar) AS role_id,

        TRY_CAST(e."region_id" AS bigint) AS server_id,

        COALESCE(
            TRY_CAST(e."total_payment" AS double),
            0
        ) / 100.0 AS payment_amount,

        CAST(e."#event_time" AS timestamp) AS abnormal_time,

        NULLIF(
            TRIM(CAST(e."battle_uid" AS varchar)),
            ''
        ) AS battle_uid,

        TRY_CAST(e."battle_type" AS integer) AS battle_type,
        TRY_CAST(e."map_id" AS integer) AS map_id,

        TRY_CAST(
            NULLIF(TRIM(CAST(e."duration" AS varchar)), '')
            AS double
        ) AS duration,

        TRY_CAST(
            NULLIF(TRIM(CAST(e."refreshCard" AS varchar)), '')
            AS double
        ) AS refresh_card,

        TRY_CAST(
            NULLIF(TRIM(CAST(e."reportHpMax" AS varchar)), '')
            AS double
        ) AS report_hp_max,

        TRY_CAST(
            NULLIF(TRIM(CAST(e."svrHpMax" AS varchar)), '')
            AS double
        ) AS svr_hp_max,

        TRY_CAST(
            NULLIF(TRIM(CAST(e."HpLost" AS varchar)), '')
            AS double
        ) AS hp_lost,

        TRY_CAST(
            NULLIF(TRIM(CAST(e."shieldHpLost" AS varchar)), '')
            AS double
        ) AS shield_hp_lost,

        CAST(NULL AS double) AS shield_hp,

        TRY_CAST(
            NULLIF(TRIM(CAST(e."HealHp" AS varchar)), '')
            AS double
        ) AS heal_hp,

        TRY_CAST(
            NULLIF(TRIM(CAST(e."attackedTimes" AS varchar)), '')
            AS double
        ) AS attacked_times

    FROM ta.v_event_41 e

    LEFT JOIN login_season l
        ON CAST(e."#account_id" AS varchar) = l.role_id
       AND CAST(e."$part_date" AS date) = l.login_date

    WHERE e."$part_event" = 'battle_check'
      AND e.${PartDate:date}
      AND TRY_CAST(e."map_id" AS integer) > 10
      AND COALESCE(
            CAST(e."domain" AS varchar),
            'release'
          ) = 'release'
      AND e."#account_id" ${Text:text}
),

filtered AS (
    SELECT *
    FROM raw
    WHERE battle_type <> 8
      AND attacked_times >= 100
),

classified AS (
    SELECT
        *,

        ARRAY_JOIN(
            FILTER(
                ARRAY[
                    CASE
                        WHEN refresh_card > 2
                        THEN '对局内刷卡次数修改'
                    END,

                    CASE
                        WHEN battle_type = 1
                         AND duration < 100
                        THEN '通关时间异常'
                    END,

                    CASE
                        WHEN hp_lost IS NULL
                        THEN '城墙扣血量为空'
                    END,

                    CASE
                        WHEN attacked_times >= 100
                         AND hp_lost = 0
                         AND shield_hp_lost = 0
                        THEN '受击但城墙护盾均未扣血'
                    END
                ],
                abnormal_name -> abnormal_name IS NOT NULL
            ),
            '、'
        ) AS abnormal_type

    FROM filtered
)

SELECT
    season_id AS "赛季ID",
    role_id AS "角色ID",
    server_id AS "服务器ID",
    ROUND(payment_amount, 2) AS "累充金额",
    abnormal_time AS "异常时间",

    abnormal_type AS "异常情况",

    refresh_card AS "修改刷卡次数",

    attacked_times AS "城墙受击次数",

    report_hp_max AS "客户端城墙血量",
    svr_hp_max AS "服务端城墙血量",

    hp_lost AS "城墙扣血量",
    shield_hp_lost AS "护盾扣血量",

    shield_hp AS "生成护盾量",
    heal_hp AS "回血量",

    ROUND(
        hp_lost / NULLIF(report_hp_max, 0),
        4
    ) AS "扣血量/客户端城墙血量",

    ROUND(duration, 2) AS "实际通关时间（秒）",

    100.0 AS "通关时间异常阈值（秒）",

    battle_uid AS "异常battle_uid",
    battle_type AS "battle_type",
    map_id AS "map_id"

FROM classified

WHERE NULLIF(TRIM(abnormal_type), '') IS NOT NULL

ORDER BY
    abnormal_time DESC,
    role_id,
    battle_uid;
