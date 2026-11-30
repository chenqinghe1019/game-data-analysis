SELECT date(openid_create_role) "新增时间"
,active_channel "激活渠道ID"
,"ad_platform" "媒体平台"
,count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END)) "新增"

,count(DISTINCT (CASE WHEN day=0 AND "1-1战斗开始">0 THEN "nb_open_id" END)) "1-1战斗开始"
,count(DISTINCT (CASE WHEN day=0 AND "1-1技能展示_1">0 THEN "nb_open_id" END)) "1-1技能展示_1"
,count(DISTINCT (CASE WHEN day=0 AND "1-1技能展示_2">0 THEN "nb_open_id" END)) "1-1技能展示_2"
,count(DISTINCT (CASE WHEN day=0 AND "1-1技能展示_3">0 THEN "nb_open_id" END)) "1-1技能展示_3"
,count(DISTINCT (CASE WHEN day=0 AND "1-1技能展示_4">0 THEN "nb_open_id" END)) "1-1技能展示_4"
,count(DISTINCT (CASE WHEN day=0 AND "1-1技能展示_5">0 THEN "nb_open_id" END)) "1-1技能展示_5"
,count(DISTINCT (CASE WHEN day=0 AND "1-1技能展示_6">0 THEN "nb_open_id" END)) "1-1技能展示_6"
,count(DISTINCT (CASE WHEN day=0 AND "1-1技能展示_7">0 THEN "nb_open_id" END)) "1-1技能展示_7"
,count(DISTINCT (CASE WHEN day=0 AND "1-1技能展示_8">0 THEN "nb_open_id" END)) "1-1技能展示_8"
,count(DISTINCT (CASE WHEN day=0 AND "1-1技能展示_9">0 THEN "nb_open_id" END)) "1-1技能展示_9"
,count(DISTINCT (CASE WHEN day=0 AND "1-1技能展示_10">0 THEN "nb_open_id" END)) "1-1技能展示_10"
,count(DISTINCT (CASE WHEN day=0 AND "1-1技能展示_11">0 THEN "nb_open_id" END)) "1-1技能展示_11"
,count(DISTINCT (CASE WHEN day=0 AND "1-1战斗结算">0 THEN "nb_open_id" END)) "1-1战斗结算"

,count(DISTINCT (CASE WHEN day=0 AND "1-2战斗开始">0 THEN "nb_open_id" END)) "1-2战斗开始"
,count(DISTINCT (CASE WHEN day=0 AND "1-2技能展示_1">0 THEN "nb_open_id" END)) "1-2技能展示_1"
,count(DISTINCT (CASE WHEN day=0 AND "1-2技能展示_2">0 THEN "nb_open_id" END)) "1-2技能展示_2"
,count(DISTINCT (CASE WHEN day=0 AND "1-2技能展示_3">0 THEN "nb_open_id" END)) "1-2技能展示_3"
,count(DISTINCT (CASE WHEN day=0 AND "1-2技能展示_4">0 THEN "nb_open_id" END)) "1-2技能展示_4"
,count(DISTINCT (CASE WHEN day=0 AND "1-2技能展示_5">0 THEN "nb_open_id" END)) "1-2技能展示_5"
,count(DISTINCT (CASE WHEN day=0 AND "1-2技能展示_6">0 THEN "nb_open_id" END)) "1-2技能展示_6"
,count(DISTINCT (CASE WHEN day=0 AND "1-2技能展示_7">0 THEN "nb_open_id" END)) "1-2技能展示_7"
,count(DISTINCT (CASE WHEN day=0 AND "1-2技能展示_8">0 THEN "nb_open_id" END)) "1-2技能展示_8"
,count(DISTINCT (CASE WHEN day=0 AND "1-2技能展示_9">0 THEN "nb_open_id" END)) "1-2技能展示_9"
,count(DISTINCT (CASE WHEN day=0 AND "1-2技能展示_10">0 THEN "nb_open_id" END)) "1-2技能展示_10"
,count(DISTINCT (CASE WHEN day=0 AND "1-2技能展示_11">0 THEN "nb_open_id" END)) "1-2技能展示_11"
,count(DISTINCT (CASE WHEN day=0 AND "1-2技能展示_12">0 THEN "nb_open_id" END)) "1-2技能展示_12"
,count(DISTINCT (CASE WHEN day=0 AND "1-2技能展示_13">0 THEN "nb_open_id" END)) "1-2技能展示_13"
,count(DISTINCT (CASE WHEN day=0 AND "1-2技能展示_14">0 THEN "nb_open_id" END)) "1-2技能展示_14"
,count(DISTINCT (CASE WHEN day=0 AND "1-2技能展示_15">0 THEN "nb_open_id" END)) "1-2技能展示_15"
,count(DISTINCT (CASE WHEN day=0 AND "1-2技能展示_16">0 THEN "nb_open_id" END)) "1-2技能展示_16"
,count(DISTINCT (CASE WHEN day=0 AND "1-2技能展示_17">0 THEN "nb_open_id" END)) "1-2技能展示_17"
,count(DISTINCT (CASE WHEN day=0 AND "1-2战斗结算">0 THEN "nb_open_id" END)) "1-2战斗结算"

,count(DISTINCT (CASE WHEN day=0 AND "1-3战斗开始">0 THEN "nb_open_id" END)) "1-3战斗开始"
,count(DISTINCT (CASE WHEN day=0 AND "1-3技能展示_1">0 THEN "nb_open_id" END)) "1-3技能展示_1"
,count(DISTINCT (CASE WHEN day=0 AND "1-3技能展示_2">0 THEN "nb_open_id" END)) "1-3技能展示_2"
,count(DISTINCT (CASE WHEN day=0 AND "1-3技能展示_3">0 THEN "nb_open_id" END)) "1-3技能展示_3"
,count(DISTINCT (CASE WHEN day=0 AND "1-3技能展示_4">0 THEN "nb_open_id" END)) "1-3技能展示_4"
,count(DISTINCT (CASE WHEN day=0 AND "1-3技能展示_5">0 THEN "nb_open_id" END)) "1-3技能展示_5"
,count(DISTINCT (CASE WHEN day=0 AND "1-3技能展示_6">0 THEN "nb_open_id" END)) "1-3技能展示_6"
,count(DISTINCT (CASE WHEN day=0 AND "1-3技能展示_7">0 THEN "nb_open_id" END)) "1-3技能展示_7"
,count(DISTINCT (CASE WHEN day=0 AND "1-3技能展示_8">0 THEN "nb_open_id" END)) "1-3技能展示_8"
,count(DISTINCT (CASE WHEN day=0 AND "1-3技能展示_9">0 THEN "nb_open_id" END)) "1-3技能展示_9"
,count(DISTINCT (CASE WHEN day=0 AND "1-3战斗结算">0 THEN "nb_open_id" END)) "1-3战斗结算"

,count(DISTINCT (CASE WHEN day=0 AND "付费次数">0 THEN "nb_open_id" END)) "首日付费"
,count(DISTINCT (CASE WHEN day=1 AND "登录次数">0 THEN "nb_open_id" END)) "次留"
,count(DISTINCT (CASE WHEN day=1 AND "付费次数">0 THEN "nb_open_id" END)) "次日付费"

FROM 
(
    SELECT 
    t_1."#account_id"
    ,"nb_open_id"
    ,"open_id"
    ,openid_create_role
    ,active_channel
    ,"ad_platform"
    ,"巨量引擎视频素材ID"
    ,"广告名称"

    ,date_diff('day',date(openid_create_role),date("$part_date")) day
    ,"登录次数"

    ,"1-1战斗开始"
    ,"1-1技能展示_1"
    ,"1-1技能展示_2"
    ,"1-1技能展示_3"
    ,"1-1技能展示_4"
    ,"1-1技能展示_5"
    ,"1-1技能展示_6"
    ,"1-1技能展示_7"
    ,"1-1技能展示_8"
    ,"1-1技能展示_9"
    ,"1-1技能展示_10"
    ,"1-1技能展示_11"
    ,"1-1战斗结算"

    ,"1-2战斗开始"
    ,"1-2技能展示_1"
    ,"1-2技能展示_2"
    ,"1-2技能展示_3"
    ,"1-2技能展示_4"
    ,"1-2技能展示_5"
    ,"1-2技能展示_6"
    ,"1-2技能展示_7"
    ,"1-2技能展示_8"
    ,"1-2技能展示_9"
    ,"1-2技能展示_10"
    ,"1-2技能展示_11"
    ,"1-2技能展示_12"
    ,"1-2技能展示_13"
    ,"1-2技能展示_14"
    ,"1-2技能展示_15"
    ,"1-2技能展示_16"
    ,"1-2技能展示_17"
    ,"1-2战斗结算"

    ,"1-3战斗开始"
    ,"1-3技能展示_1"
    ,"1-3技能展示_2"
    ,"1-3技能展示_3"
    ,"1-3技能展示_4"
    ,"1-3技能展示_5"
    ,"1-3技能展示_6"
    ,"1-3技能展示_7"
    ,"1-3技能展示_8"
    ,"1-3技能展示_9"
    ,"1-3战斗结算"

    ,"付费次数"
    ,"付费金额"

    FROM 
    (
        SELECT "#account_id","nb_open_id","open_id",openid_create_role,active_channel,"ad_platform","巨量引擎视频素材ID","广告名称"
        FROM 
        (
            SELECT "#account_id"
            ,"nb_open_id"
            ,"open_id"
            ,date(min(from_unixtime("create_role_time")) over(partition by "nb_open_id")) openid_create_role
            ,FIRST_VALUE("channel_id") OVER(PARTITION BY "nb_open_id" ORDER BY from_unixtime("create_role_time")) active_channel
            ,"ad_platform"
            ,"advertiser_id" "广告主ID"
            ,"campaign_id" "广告计划ID"
            ,"campaign_name" "广告计划名称"
            ,"creative_id" "广告创意ID"
            ,"creative_name" "广告创意名称"
            ,"ad_id" "广告ID"
            ,"mid3" "巨量引擎视频素材ID"
            ,"ad_name" "广告名称"
            ,"operator_name" "优化师"
            ,"turbo_promoted_object_id" "推广活动ID"
            ,"turbo_promoted_object_name" "推广活动名称"
            FROM ta.v_user_44
            WHERE "domain"='release'
        ) a
        WHERE date(openid_create_role)>=date('2025-11-05')
          AND active_channel${Number:number1}
          AND "ad_platform"${Text:text2}
          AND date(openid_create_role)${Time:time3}
    ) t_1

    LEFT JOIN 
    (
        SELECT "#account_id"
        ,"$part_date"
        ,count(DISTINCT CASE WHEN "$part_event" in ('ta_app_start','ta_app_end','active_log','in_out_log') THEN "#event_time" END) "登录次数"

        ,count(DISTINCT CASE WHEN "$part_event" in ('battle_start') AND "map_id"=10001 THEN "#event_time" END) "1-1战斗开始"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10001 AND event_seq=1 THEN "#event_time" END) "1-1技能展示_1"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10001 AND event_seq=2 THEN "#event_time" END) "1-1技能展示_2"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10001 AND event_seq=3 THEN "#event_time" END) "1-1技能展示_3"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10001 AND event_seq=4 THEN "#event_time" END) "1-1技能展示_4"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10001 AND event_seq=5 THEN "#event_time" END) "1-1技能展示_5"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10001 AND event_seq=6 THEN "#event_time" END) "1-1技能展示_6"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10001 AND event_seq=7 THEN "#event_time" END) "1-1技能展示_7"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10001 AND event_seq=8 THEN "#event_time" END) "1-1技能展示_8"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10001 AND event_seq=9 THEN "#event_time" END) "1-1技能展示_9"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10001 AND event_seq=10 THEN "#event_time" END) "1-1技能展示_10"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10001 AND event_seq=11 THEN "#event_time" END) "1-1技能展示_11"
        ,count(DISTINCT CASE WHEN "$part_event" in ('battle_result') AND "map_id"=10001 THEN "#event_time" END) "1-1战斗结算"

        ,count(DISTINCT CASE WHEN "$part_event" in ('battle_start') AND "map_id"=10002 THEN "#event_time" END) "1-2战斗开始"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10002 AND event_seq=1 THEN "#event_time" END) "1-2技能展示_1"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10002 AND event_seq=2 THEN "#event_time" END) "1-2技能展示_2"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10002 AND event_seq=3 THEN "#event_time" END) "1-2技能展示_3"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10002 AND event_seq=4 THEN "#event_time" END) "1-2技能展示_4"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10002 AND event_seq=5 THEN "#event_time" END) "1-2技能展示_5"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10002 AND event_seq=6 THEN "#event_time" END) "1-2技能展示_6"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10002 AND event_seq=7 THEN "#event_time" END) "1-2技能展示_7"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10002 AND event_seq=8 THEN "#event_time" END) "1-2技能展示_8"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10002 AND event_seq=9 THEN "#event_time" END) "1-2技能展示_9"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10002 AND event_seq=10 THEN "#event_time" END) "1-2技能展示_10"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10002 AND event_seq=11 THEN "#event_time" END) "1-2技能展示_11"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10002 AND event_seq=12 THEN "#event_time" END) "1-2技能展示_12"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10002 AND event_seq=13 THEN "#event_time" END) "1-2技能展示_13"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10002 AND event_seq=14 THEN "#event_time" END) "1-2技能展示_14"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10002 AND event_seq=15 THEN "#event_time" END) "1-2技能展示_15"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10002 AND event_seq=16 THEN "#event_time" END) "1-2技能展示_16"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10002 AND event_seq=17 THEN "#event_time" END) "1-2技能展示_17"
        ,count(DISTINCT CASE WHEN "$part_event" in ('battle_result') AND "map_id"=10002 THEN "#event_time" END) "1-2战斗结算"

        ,count(DISTINCT CASE WHEN "$part_event" in ('battle_start') AND "map_id"=10003 THEN "#event_time" END) "1-3战斗开始"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10003 AND event_seq=1 THEN "#event_time" END) "1-3技能展示_1"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10003 AND event_seq=2 THEN "#event_time" END) "1-3技能展示_2"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10003 AND event_seq=3 THEN "#event_time" END) "1-3技能展示_3"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10003 AND event_seq=4 THEN "#event_time" END) "1-3技能展示_4"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10003 AND event_seq=5 THEN "#event_time" END) "1-3技能展示_5"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10003 AND event_seq=6 THEN "#event_time" END) "1-3技能展示_6"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10003 AND event_seq=7 THEN "#event_time" END) "1-3技能展示_7"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10003 AND event_seq=8 THEN "#event_time" END) "1-3技能展示_8"
        ,count(DISTINCT CASE WHEN "$part_event"='rogue_skill_show' AND "map_id"=10003 AND event_seq=9 THEN "#event_time" END) "1-3技能展示_9"
        ,count(DISTINCT CASE WHEN "$part_event" in ('battle_result') AND "map_id"=10003 THEN "#event_time" END) "1-3战斗结算"

        ,count(DISTINCT CASE WHEN "$part_event" in ('pay_log') AND "payment">0 THEN "#event_time" END) "付费次数"
        ,sum(CASE WHEN "$part_event"='pay_log' AND "payment">0 THEN ("payment"/100) END) "付费金额"

        FROM 
        (
            SELECT "#account_id"
            ,"$part_date"
            ,"#event_time"
            ,"$part_event"
            ,"map_id"
            ,"battle_uid"
            ,"payment"
            ,row_number() over (
                partition by "#account_id","$part_event","map_id","battle_uid"
                ORDER BY "#event_time"
            ) event_seq
            FROM ta.v_event_44
            WHERE "$part_event" in (
                'ta_app_start','ta_app_end','active_log','in_out_log',
                'pay_log','battle_start','rogue_skill_show','battle_result'
            )
              AND date("$part_date")${Time:time3}
              AND (
                    CASE
                        WHEN "$part_event" in ('battle_start','battle_result','rogue_skill_show')
                            THEN "map_id" in (10001,10002,10003)
                        ELSE "map_id" IS NULL
                    END
              )
        )
        GROUP BY "#account_id","$part_date"
    ) t_2
    ON t_1."#account_id"=t_2."#account_id"
    --- WHERE t_1."#account_id"='lVAx4f5hydUZZSY'
)
GROUP BY date(openid_create_role),active_channel,"ad_platform"
ORDER BY date(openid_create_role) DESC, active_channel, "ad_platform"