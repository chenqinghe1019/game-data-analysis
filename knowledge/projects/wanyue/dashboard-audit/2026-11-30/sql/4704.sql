SELECT 
date(logindate) "日期",
"ad_platform" "媒体平台",
"region_id" "服务器ID",
count(DISTINCT if(login_days=1,"nb_open_id",NULL)) "新增玩家数",
count(DISTINCT if(pay_days=1 ,"nb_open_id",NULL)) "新增首日付费玩家数",
round(sum(if(pay_days=1,payment,0)),0) "新增首日充值金额",
cast(if(count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0,0,
count(DISTINCT if(pay_days=1 ,"nb_open_id",NULL))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL))) AS varchar)||'%' "新增首日付费率",
if(count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0,0,
round(sum(if(pay_days=1,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2)) "新增首日ARPU",
if(count(DISTINCT if(pay_days=1,"nb_open_id",NULL))=0,0,
round(sum(if(pay_days=1,payment,0))*1.00/count(DISTINCT if(pay_days=1,"nb_open_id",NULL)),2)) "新增首日ARPPU",
----------------------------- 新增 --------------------------------------
round(sum(if("system"='ios',payment,0)),2) "IOS内购流水",
round(sum(if("system"<>'ios',payment,0)),2) "安卓内购流水",
round(sum(payment),2) "内购流水",
count(DISTINCT "nb_open_id") "DAU",

count(DISTINCT if(payment>0 ,"nb_open_id",NULL)) "付费人数",
cast(if(count(DISTINCT "nb_open_id")=0,0,
count(DISTINCT if(payment>0 ,"nb_open_id",NULL))*1.00*100/count(DISTINCT "nb_open_id")) AS varchar)||'%' "付费率",
if(count(DISTINCT "nb_open_id")=0,0,
round(sum(payment)*1.00/count(DISTINCT  "nb_open_id"),2)) "ARPU",
if(count(DISTINCT if(payment>0 ,"nb_open_id",NULL))=0,0,
round(sum(payment)*1.00/count(DISTINCT if(payment>0 ,"nb_open_id",NULL)),2)) "ARPPU"


FROM 
(

SELECT t_3."#account_id","nick_name","region_id","open_id","nb_open_id",active_channel,openid_create_role,"ad_platform",
"system",logindate,paydate,payment,
date_diff('day',date(openid_create_role),date(logindate))+1 login_days,
date_diff('day',date(openid_create_role),date(paydate))+1 pay_days

FROM 
(
SELECT t_1."#account_id",logindate,paydate,"system",payment
FROM 
(
SELECT "#account_id","$part_date" logindate,count(1) logintimes
FROM ta.v_event_44 WHERE "$part_event" in ('ta_mg_show','active_log','in_out_log') AND ${PartDate:date1} 
GROUP BY "#account_id","$part_date"
) t_1
LEFT JOIN 
(
SELECT "system","#account_id","$part_event","$part_date" paydate,("payment"/100) payment
FROM ta.v_event_44 WHERE "$part_event" in ('pay_log') AND ${PartDate:date1}  AND "payment">0 
) t_2
ON t_1."#account_id"=t_2."#account_id" AND t_1.logindate=t_2.paydate
) t_3
LEFT JOIN 
(
SELECT "#account_id","nick_name","region_id","open_id","nb_open_id",
from_unixtime("create_role_time") create_time,
min(from_unixtime("create_role_time")) over(partition by "nb_open_id") openid_create_role,
"channel_id" reg_channel,
FIRST_VALUE("channel_id") OVER(PARTITION BY "nb_open_id" ORDER BY from_unixtime("create_role_time"))  active_channel,
"latest_online_time",
if("ad_platform" IS NULL,'自然量',"ad_platform") "ad_platform","domain"
FROM ta.v_user_44  WHERE  "domain"='release'
) t_4
ON t_3."#account_id"=t_4."#account_id"
WHERE "domain"='release' 
)
WHERE date_format(openid_create_role, '%Y-%m-%d %T:%M')>='2025-12-19 11:53'  ----- 限制事件时间
AND active_channel${Number:number4} 
AND "ad_platform"${Text:text3} 
AND "region_id" ${Number:number5}

GROUP BY date(logindate) ,"ad_platform" ,"region_id"
ORDER BY date(logindate) DESC ,"ad_platform" ,"region_id" 