SELECT c."#account_id","ad_platform","region_id",date(create_time) create_time,end_time,"battle_type","map_id","battle_result",paydate,paytime,"product_id","product_name","product_type", payment,longtime,first_pay
FROM 

(
SELECT "#account_id",end_time,"battle_type","map_id","battle_result",paydate,paytime,"product_id","product_name","product_type", payment,longtime,first_pay
FROM 
(

SELECT  a."#account_id",a."#event_time" end_time,"power","battle_uid","battle_type","map_id","battle_result",
paydate,b."#event_time" paytime,"product_id","product_name","product_type", payment,first_pay,
date_diff('second',a."#event_time",b."#event_time") longtime,
rank() over(partition by a."#account_id" ORDER BY date_diff('second',a."#event_time",b."#event_time")) paixu

FROM 
(
SELECT "#account_id","#event_time","$part_date","power","battle_uid","battle_type","map_id","battle_array","destroy_time",if(cardinality(destroy_time)=3,'lost','win') battle_result
FROM v_event_41 WHERE "$part_event"='battle_result' 
AND "$part_date">='2025-12-19' AND  date_format("#event_time", '%Y-%m-%d %T:%M')>='2025-12-19 11:53'  ----- 限制事件时间
AND date("$part_date")${Time:time1} 
) a
LEFT JOIN 
(
SELECT "#account_id","$part_date" paydate,"#event_time","product_id","product_name","product_type",("payment"/100) payment
,min("#event_time") over(partition by "#account_id") first_paytime
,if(min("#event_time") over(partition by "#account_id")="#event_time",1,0) first_pay
FROM v_event_41 WHERE "$part_event" in ('pay_log') 
AND "$part_date">='2025-12-19' AND  date_format("#event_time", '%Y-%m-%d %T:%M')>='2025-12-19 11:53'  ----- 限制事件时间
AND date("$part_date")${Time:time1} AND "payment">0
) b
ON a."#account_id"=b."#account_id" AND a."#event_time"<=b."#event_time"
)
WHERE paixu=1 AND first_pay=1
) c
LEFT JOIN 
(
SELECT "#account_id","nick_name","region_id","open_id","nb_open_id",
"create_role_time" create_time,
min("create_role_time") over(partition by "nb_open_id") openid_create_role,
"channel_id" reg_channel,
FIRST_VALUE("channel_id") OVER(PARTITION BY "nb_open_id" ORDER BY "create_role_time")  active_channel,
"latest_online_time",
if("ad_platform" IS NULL,'自然量',"ad_platform") "ad_platform","domain"
FROM ta.v_user_41  WHERE  "domain"='release'
) d
ON c."#account_id"=d."#account_id"
AND date(create_time)${Time:time1} 