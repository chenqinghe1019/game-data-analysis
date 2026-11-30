SELECT 
date(openid_create_role) "新增日期",
hour(openid_create_role) "新增日期(h)",
"ad_platform" "媒体平台",
count(DISTINCT if(login_days=1,"open_id",NULL)) "新增玩家数",
count(DISTINCT if(map101_days=1,"open_id",NULL)) "新增1-1玩家数",
count(DISTINCT if(map103_days=1,"open_id",NULL)) "新增1-3玩家数",
count(DISTINCT if(pay_days=1,"open_id",NULL)) "新增首日付费玩家数",


if(count(DISTINCT if(login_days=1,"open_id",NULL))=0,0,
count(DISTINCT if(map101_days=1,"open_id",NULL))*1.00000/count(DISTINCT if(login_days=1,"open_id",NULL))) "1-1转化率",

if(count(DISTINCT if(login_days=1,"open_id",NULL))=0,0,
count(DISTINCT if(map103_days=1,"open_id",NULL))*1.00000/count(DISTINCT if(login_days=1,"open_id",NULL))) "1-3转化率",

if(count(DISTINCT if(login_days=1,"open_id",NULL))=0,0,
count(DISTINCT if(pay_days=1,"open_id",NULL))*1.00000/count(DISTINCT if(login_days=1,"open_id",NULL))) "付费转化率"


FROM 

(
SELECT 

t_5."#account_id","open_id",openid_create_role,"ad_platform"
,date_diff('day',date(openid_create_role),date(logindate))+1 login_days
,date_diff('day',date(openid_create_role),date(battle_date_101))+1 map101_days
,date_diff('day',date(openid_create_role),date(battle_date_103))+1 map103_days
,date_diff('day',date(openid_create_role),date(paydate))+1 pay_days


FROM 

(
SELECT t_3. "#account_id",battle_date_101,battle_date_103,logindate,paydate,payment

FROM 
(
    SELECT t_1. "#account_id",logindate,paydate,payment
    FROM 
    (
        SELECT "#account_id","$part_event","$part_date" logindate,count(1)
        
        FROM v_event_22 WHERE "$part_event" in ('log_in_out') 
        
        AND date("$part_date")${Time:time2}   AND  date_format("#event_time", '%Y-%m-%d %T:%M')>='2024-05-23 10:49'  ----- 限制事件时间
         AND "domain"='release' 
        AND "#account_id" in ( SELECT "#account_id"   FROM ta.v_user_22  WHERE  date_format("#active_time", '%Y-%m-%d %T:%M')>='2024-05-23 10:49' AND "#reg_time" IS NOT NULL AND "domain"='release')----- 限制激活时间
        GROUP BY "#account_id","$part_event","$part_date"
    ) t_1
    LEFT JOIN 
    (
        SELECT "#account_id","$part_event","$part_date" paydate,("payment"/100) payment,"total_payment"
        
        FROM v_event_22 WHERE "$part_event" in ('pay_log') 
        
        AND date("$part_date")${Time:time2}   AND  date_format("#event_time", '%Y-%m-%d %T:%M')>='2024-05-23 10:49'  ----- 限制事件时间
         AND "domain"='release' 
        AND "change_reason"=1 AND "pay_result"=1
        AND "#account_id" in ( SELECT "#account_id"   FROM ta.v_user_22  WHERE  date_format("#active_time", '%Y-%m-%d %T:%M')>='2024-05-23 10:49' AND "#reg_time" IS NOT NULL AND "domain"='release')----- 限制激活时间
    ) t_2
    ON t_1."#account_id"=t_2."#account_id" 
) t_3
LEFT JOIN 
(
        SELECT "open_id","#account_id","map_id",if("map_id"=101,date("#event_time"),null)  battle_date_101,if("map_id"=103,date("#event_time"),null)  battle_date_103
        FROM v_event_22 WHERE "$part_event"='battle_result'
        AND date("$part_date")${Time:time2}   AND  date_format("#event_time", '%Y-%m-%d %T:%M')>='2024-05-23 10:49'  ----- 限制事件时间
         AND "domain"='release' 
        AND "battle_type" in ('1','BattleSection') -------------------- 主线
        AND "#account_id" in ( SELECT "#account_id"   FROM ta.v_user_22  WHERE  date_format("#active_time", '%Y-%m-%d %T:%M')>='2024-05-23 10:49' AND "#reg_time" IS NOT NULL AND "domain"='release')----- 限制激活时间
        AND  "map_id" in (101,103)
) t_4
ON t_3."#account_id"=t_4."#account_id" 
) t_5

LEFT JOIN 
(
        SELECT "ad_platform","ad_openid","open_id","#account_id","region_id","#distinct_id","#active_time","#reg_time",from_unixtime("create_role_time") create_time,
        min("#active_time") over(partition by "open_id") openid_active,
        min("#reg_time") over(partition by "open_id") openid_reg,
        min(from_unixtime("create_role_time")) over(partition by "open_id") openid_create_role,
        min("region_id") over(partition by "open_id") openid_region_id
    
        FROM ta.v_user_22  WHERE date_format("#active_time", '%Y-%m-%d %T:%M')>='2024-05-23 10:49' AND "#reg_time" IS NOT NULL AND "domain"='release'----- 限制激活时间
) t_6
ON  t_5."#account_id"=t_6."#account_id"

)
WHERE date(openid_create_role)${Time:time2} 
GROUP BY date(openid_create_role),hour(openid_create_role)  ,"ad_platform"
ORDER BY date(openid_create_role) DESC ,hour(openid_create_role) DESC 
