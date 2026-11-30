SELECT date(openid_create_role) "新增时间","ad_platform" "媒体平台","广告主ID","广告计划ID","广告计划名称","广告ID","广告名称","优化师","推广活动ID","推广活动名称","广告创意ID","广告创意名称","巨量引擎视频素材ID",
count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END)) "新增",
count(DISTINCT (CASE WHEN day=0 AND "1-1战斗开始">0 THEN "nb_open_id" END)) "1-1战斗开始",
count(DISTINCT (CASE WHEN day=0 AND "1-1战斗结算">0 THEN "nb_open_id" END)) "1-1战斗结算",
count(DISTINCT (CASE WHEN day=0 AND "1-2战斗开始">0 THEN "nb_open_id" END)) "1-2战斗开始",
count(DISTINCT (CASE WHEN day=0 AND "1-2战斗结算">0 THEN "nb_open_id" END)) "1-2战斗结算",
count(DISTINCT (CASE WHEN day=0 AND "1-3战斗开始">0 THEN "nb_open_id" END)) "1-3战斗开始",
count(DISTINCT (CASE WHEN day=0 AND "1-3战斗结算">0 THEN "nb_open_id" END)) "1-3战斗结算",
count(DISTINCT (CASE WHEN day=0 AND "付费次数">0 THEN "nb_open_id" END)) "首日付费",
count(DISTINCT (CASE WHEN day=1 AND "登录次数">0 THEN "nb_open_id" END)) "次留"
FROM 
(

SELECT 
t_1."#account_id","nb_open_id","open_id",openid_create_role,active_channel,"ad_platform"
,"广告主ID","广告计划ID","广告计划名称","广告ID","广告名称","优化师","推广活动ID","推广活动名称","广告创意ID","广告创意名称","巨量引擎视频素材ID"
,date_diff('day',date(openid_create_role),date("$part_date")) day
,"登录次数"
,"1-1战斗开始"
,"1-1战斗结算"
,"1-2战斗开始"
,"1-2战斗结算"
,"1-3战斗开始"
,"1-3战斗结算"
,"付费次数","付费金额"
FROM 
(
    SELECT "#account_id","nb_open_id","open_id",date(min(from_unixtime("create_role_time")) over(partition by "nb_open_id")) openid_create_role
    ,FIRST_VALUE("channel_id") OVER(PARTITION BY "nb_open_id" ORDER BY from_unixtime("create_role_time"))  active_channel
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
    FROM ta.v_user_44   WHERE  "domain"='release'
) t_1
LEFT JOIN 
(
    SELECT  "#account_id","$part_date"
    ,count(DISTINCT logintime) "登录次数"
    ,count(DISTINCT battle_star_time_101) "1-1战斗开始"
    ,count(DISTINCT battle_end_time_101) "1-1战斗结算"
    ,count(DISTINCT battle_star_time_102) "1-2战斗开始"
    ,count(DISTINCT battle_end_time_102) "1-2战斗结算"
    ,count(DISTINCT battle_star_time_103) "1-3战斗开始"
    ,count(DISTINCT battle_end_time_103) "1-3战斗结算"
    ,count(DISTINCT paytime) "付费次数"
    ,sum(payment) "付费金额"
    
    FROM 
    (
    SELECT "#account_id","$part_date","#event_time","$part_event"
    ,(CASE WHEN "$part_event" in ('ta_app_start','ta_app_end','active_log','in_out_log') THEN "#event_time" END) logintime  ---- 登录登出行为
    ,(CASE WHEN "$part_event" in ('battle_start') AND "map_id"=10001 THEN "#event_time" END)  battle_star_time_101 ---- 1-1开始战斗
    ,(CASE WHEN "$part_event" in ('battle_result') AND "map_id"=10001 THEN "#event_time" END)  battle_end_time_101 ---- 1-1开始结算
    ,(CASE WHEN "$part_event" in ('battle_start') AND "map_id"=10002 THEN "#event_time" END)  battle_star_time_102 ---- 1-2开始战斗
    ,(CASE WHEN "$part_event" in ('battle_result') AND "map_id"=10002 THEN "#event_time" END)  battle_end_time_102 ---- 1-2开始结算
    ,(CASE WHEN "$part_event" in ('battle_start') AND "map_id"=10003 THEN "#event_time" END)  battle_star_time_103 ---- 1-3开始战斗
    ,(CASE WHEN "$part_event" in ('battle_result') AND "map_id"=10003 THEN "#event_time" END)  battle_end_time_103 ---- 1-3开始结算
    ,(CASE WHEN "$part_event" in ('pay_log') THEN "#event_time" END) paytime  ---- 付费行为
    ,(CASE WHEN "$part_event"='pay_log' AND  "payment">0 THEN ("payment"/100) END) payment ---- 付费金额
    
    FROM ta.v_event_44 WHERE "$part_event" in ('ta_app_start','ta_app_end','active_log','in_out_log','pay_log','battle_start','battle_result')  
    AND date("$part_date")${Time:time1}
    AND (CASE WHEN "$part_event" in ('battle_start','battle_result') THEN "map_id" in (10001,10002,10003) ELSE "map_id" IS NULL END)
    )
    GROUP BY "#account_id","$part_date"
) t_2
ON t_1."#account_id"=t_2."#account_id"
WHERE date(openid_create_role)${Time:time2} AND "ad_platform"${Text:text3} 
)
WHERE "广告ID"${Text:text4} 
GROUP BY date(openid_create_role) ,"ad_platform" ,"广告主ID","广告计划ID","广告计划名称","广告ID","广告名称","优化师","推广活动ID","推广活动名称","广告创意ID","广告创意名称","巨量引擎视频素材ID"
ORDER BY date(openid_create_role) DESC ,"ad_platform" ,"广告主ID","广告计划ID","广告计划名称","广告ID","广告名称","优化师","推广活动ID","推广活动名称","广告创意ID","广告创意名称","巨量引擎视频素材ID"