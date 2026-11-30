SELECT date(openid_create_role) "新增时间",
count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END)) "新增",
count(DISTINCT (CASE WHEN day=0 AND "1-1战斗开始">0 THEN "nb_open_id" END)) "1-1战斗开始",
count(DISTINCT (CASE WHEN day=0 AND "1-1战斗结算">0 THEN "nb_open_id" END)) "1-1战斗结算",
count(DISTINCT (CASE WHEN day=0 AND "1-2战斗开始">0 THEN "nb_open_id" END)) "1-2战斗开始",
count(DISTINCT (CASE WHEN day=0 AND "1-2战斗结算">0 THEN "nb_open_id" END)) "1-2战斗结算",
count(DISTINCT (CASE WHEN day=0 AND "1-3战斗开始">0 THEN "nb_open_id" END)) "1-3战斗开始",
count(DISTINCT (CASE WHEN day=0 AND "1-3战斗结算">0 THEN "nb_open_id" END)) "1-3战斗结算",

count(DISTINCT (CASE WHEN day=0 AND "付费次数">0 THEN "nb_open_id" END)) "首日付费",
count(DISTINCT (CASE WHEN day=1 AND "登录次数">0 THEN "nb_open_id" END)) "次留",




if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "1-1战斗开始">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "1-1开始漏斗%",
if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "1-1战斗结算">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "1-1结算漏斗%",

if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "1-2战斗开始">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "1-2开始漏斗%",
if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "1-2战斗结算">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "1-2结算漏斗%",

if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "1-3战斗开始">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "1-3开始漏斗%",
if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "1-3战斗结算">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "1-3结算漏斗%",

if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "2-1战斗开始">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "2-1开始漏斗%",
if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "2-1战斗结算">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "2-1结算漏斗%",

if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "2-2战斗开始">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "2-2开始漏斗%",
if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "2-2战斗结算">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "2-2结算漏斗%",

if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "2-3战斗开始">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "2-3开始漏斗%",
if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "2-3战斗结算">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "2-3结算漏斗%",

if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "3-1战斗开始">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "3-1开始漏斗%",
if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "3-1战斗结算">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "3-1结算漏斗%",

if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "3-2战斗开始">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "3-2开始漏斗%",
if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "3-2战斗结算">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "3-2结算漏斗%",

if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "3-3战斗开始">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "3-3开始漏斗%",
if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "3-3战斗结算">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "3-3结算漏斗%",

if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=0 AND "付费次数">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "付费率%",

if(count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))=0,0,
count(DISTINCT (CASE WHEN day=1 AND "登录次数">0 THEN "nb_open_id" END))*1.000/count(DISTINCT (CASE WHEN day=0 AND "登录次数">0 THEN "nb_open_id" END))) "次留%"
FROM 
(
SELECT 
t_1."#account_id","nb_open_id","open_id",openid_create_role,active_channel,"ad_platform"
,date_diff('day',date(openid_create_role),date("$part_date")) day
,"登录次数"
,"1-1战斗开始"
,"1-1战斗结算"
,"1-2战斗开始"
,"1-2战斗结算"
,"1-3战斗开始"
,"1-3战斗结算"
,"2-1战斗开始"
,"2-1战斗结算"
,"2-2战斗开始"
,"2-2战斗结算"
,"2-3战斗开始"
,"2-3战斗结算"
,"3-1战斗开始"
,"3-1战斗结算"
,"3-2战斗开始"
,"3-2战斗结算"
,"3-3战斗开始"
,"3-3战斗结算"
,"付费次数","付费金额"
FROM 
(
    SELECT "#account_id",if("open_id" IS NULL,"nb_open_id","open_id") "nb_open_id","open_id",date(min(from_unixtime("create_role_time")) over(partition by if("open_id" IS NULL,"nb_open_id","open_id"))) openid_create_role
    ,FIRST_VALUE(if("channel_id" IS NULL,'2',"channel_id")) OVER(PARTITION BY if("open_id" IS NULL,"nb_open_id","open_id") ORDER BY from_unixtime("create_role_time"))  active_channel
    ,if("ad_platform" IS NULL ,'nature',"ad_platform" ) "ad_platform" 
    ,"ad_adverser_id" "广告主ID"
    ,"ad_campaign_id" "广告计划ID"
    ,"ad_campaign_name" "广告计划名称"
    ,"ad_creative_id" "广告创意ID"
    ,"ad_creative_name" "广告创意名称"
    ,"ad_id" "广告ID"
    ,"ad_mid3" "巨量引擎视频素材ID"
    ,"ad_name" "广告名称"
    ,"ad_operator_name" "优化师"
    ,"ad_promoted_id" "推广活动ID"
    ,"ad_promoted_name" "推广活动名称"
    FROM ta.v_user_22   WHERE  "domain"='release' 
) t_1
LEFT JOIN 
(
    SELECT  "#account_id","$part_date"
    ,count(DISTINCT logintime) "登录次数"
    ,count(DISTINCT battle_logt_time_101) "1-1战斗开始"
    ,count(DISTINCT   battle_end_time_101) "1-1战斗结算"
    ,count(DISTINCT battle_logt_time_102) "1-2战斗开始"
    ,count(DISTINCT   battle_end_time_102) "1-2战斗结算"
    ,count(DISTINCT battle_logt_time_103) "1-3战斗开始"
    ,count(DISTINCT   battle_end_time_103) "1-3战斗结算"
    ,count(DISTINCT battle_start_time_201) "2-1战斗开始"
    ,count(DISTINCT   battle_end_time_201) "2-1战斗结算"
    ,count(DISTINCT battle_start_time_202) "2-2战斗开始"
    ,count(DISTINCT   battle_end_time_202) "2-2战斗结算"
    ,count(DISTINCT battle_start_time_203) "2-3战斗开始"
    ,count(DISTINCT   battle_end_time_203) "2-3战斗结算"
    ,count(DISTINCT battle_start_time_301) "3-1战斗开始"
    ,count(DISTINCT   battle_end_time_301) "3-1战斗结算"
    ,count(DISTINCT battle_start_time_302) "3-2战斗开始"
    ,count(DISTINCT   battle_end_time_302) "3-2战斗结算"
    ,count(DISTINCT battle_start_time_303) "3-3战斗开始"
    ,count(DISTINCT   battle_end_time_303) "3-3战斗结算"
    ,count(DISTINCT paytime) "付费次数"
    ,sum(payment) "付费金额"
    
    FROM 
    (
    SELECT "#account_id","$part_date","#event_time","$part_event"
    ,(CASE WHEN "$part_event" in ('ta_app_start','ta_app_end','active_log','log_in_out') THEN "#event_time" END) logintime  ---- 登录登出行为
    ,(CASE WHEN "$part_event" in ('battle_log') AND "map_id"=101 THEN "#event_time" END)  battle_logt_time_101 ---- 1-1开始战斗
    ,(CASE WHEN "$part_event" in ('battle_result') AND "map_id"=101 THEN "#event_time" END)  battle_end_time_101 ---- 1-1开始结算
    ,(CASE WHEN "$part_event" in ('battle_log') AND "map_id"=102 THEN "#event_time" END)  battle_logt_time_102 ---- 1-2开始战斗
    ,(CASE WHEN "$part_event" in ('battle_result') AND "map_id"=102 THEN "#event_time" END)  battle_end_time_102 ---- 1-2开始结算
    ,(CASE WHEN "$part_event" in ('battle_log') AND "map_id"=103 THEN "#event_time" END)  battle_logt_time_103 ---- 1-3开始战斗
    ,(CASE WHEN "$part_event" in ('battle_result') AND "map_id"=103 THEN "#event_time" END)  battle_end_time_103 ---- 1-3开始结算
    ,(CASE WHEN "$part_event" in ('battle_log')  AND "map_id"=201 THEN "#event_time" END)  battle_start_time_201 ---- 2-1开始战斗
    ,(CASE WHEN "$part_event" in ('battle_result') AND "map_id"=201 THEN "#event_time" END)  battle_end_time_201 ---- 2-1开始结算
    ,(CASE WHEN "$part_event" in ('battle_log')  AND "map_id"=202 THEN "#event_time" END)  battle_start_time_202 ---- 2-2开始战斗
    ,(CASE WHEN "$part_event" in ('battle_result') AND "map_id"=202 THEN "#event_time" END)  battle_end_time_202 ---- 2-2开始结算
    ,(CASE WHEN "$part_event" in ('battle_log')  AND "map_id"=203 THEN "#event_time" END)  battle_start_time_203 ---- 2-3开始战斗
    ,(CASE WHEN "$part_event" in ('battle_result') AND "map_id"=203 THEN "#event_time" END)  battle_end_time_203 ---- 2-3开始结算
    ,(CASE WHEN "$part_event" in ('battle_log')  AND "map_id"=301 THEN "#event_time" END)  battle_start_time_301 ---- 3-1开始战斗
    ,(CASE WHEN "$part_event" in ('battle_result') AND "map_id"=301 THEN "#event_time" END)  battle_end_time_301 ---- 3-1开始结算
    ,(CASE WHEN "$part_event" in ('battle_log')  AND "map_id"=302 THEN "#event_time" END)  battle_start_time_302 ---- 3-2开始战斗
    ,(CASE WHEN "$part_event" in ('battle_result') AND "map_id"=302 THEN "#event_time" END)  battle_end_time_302 ---- 3-2开始结算
    ,(CASE WHEN "$part_event" in ('battle_log')  AND "map_id"=303 THEN "#event_time" END)  battle_start_time_303 ---- 3-3开始战斗
    ,(CASE WHEN "$part_event" in ('battle_result') AND "map_id"=303 THEN "#event_time" END)  battle_end_time_303 ---- 3-3开始结算
    ,(CASE WHEN "$part_event" in ('pay_log') AND  "payment">0  THEN "#event_time" END) paytime  ---- 付费行为
    ,(CASE WHEN "$part_event"='pay_log' AND  "payment">0 THEN ("payment"/100) END) payment ---- 付费金额
    
    FROM ta.v_event_22 WHERE "$part_event" in ('ta_app_start','ta_app_end','active_log','log_in_out','pay_log','battle_log','battle_result')  
    AND date("$part_date")${Time:time1}
    AND (CASE WHEN "$part_event" in ('battle_log','battle_result') THEN "map_id" in (101,102,103,201,202,203,301,302,303) ELSE "map_id" IS NULL END)
    )
    GROUP BY "#account_id","$part_date"
) t_2
ON t_1."#account_id"=t_2."#account_id"
WHERE date(openid_create_role)${Time:time2} AND "ad_platform"${Text:text3} 
)
GROUP BY date(openid_create_role)
ORDER BY date(openid_create_role) DESC 