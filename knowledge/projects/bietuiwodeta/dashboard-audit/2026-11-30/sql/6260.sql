SELECT 
date(openid_create_role) "新增日期",
"ad_platform" "媒体平台",
"region_id" "服务器ID",
count(DISTINCT (CASE WHEN days=1 AND login_times>0 THEN "nb_open_id" END)) "新增",
count(DISTINCT (CASE WHEN days=1 AND pay_times>0 THEN "nb_open_id" END)) "新增首日付费人数",
sum((CASE WHEN days=1 AND pay_times>0 THEN payment END)) "新增首日付费金额",

CAST(if(count(DISTINCT (CASE WHEN days=1 AND login_times>0 THEN "nb_open_id" END))=0,0, ---- 首日登录人数
round(count(DISTINCT (CASE WHEN days=1 AND pay_times>0 THEN "nb_open_id" END))*1.00*100/count(DISTINCT (CASE WHEN days=1 AND login_times>0 THEN "nb_open_id" END)),2)) AS varchar) || '%' "新增首日付费率",

if(count(DISTINCT (CASE WHEN days=1 AND pay_times>0 THEN "nb_open_id" END))=0,0,
round(sum((CASE WHEN days=1 AND pay_times>0 THEN pay_times END))*1.00/count(DISTINCT (CASE WHEN days=1 AND pay_times>0 THEN "nb_open_id" END)),2)) "新增首日人均付费次数",

if(count(DISTINCT (CASE WHEN days=1 AND pay_times>0 THEN "nb_open_id" END))=0,0, ---- 首日付费人数
round(sum((CASE WHEN days=1 AND pay_times>0 THEN payment END))/count(DISTINCT (CASE WHEN days=1 AND pay_times>0 THEN "nb_open_id" END)),2)) "新增首日ARPPU",

if(count(DISTINCT (CASE WHEN days=1 AND login_times>0 THEN "nb_open_id" END))=0,0,
round(sum((CASE WHEN days=1 AND payment>0 THEN payment END))*1.00/count(DISTINCT (CASE WHEN days=1 AND login_times>0 THEN "nb_open_id" END)),2)) "LTV1",

if(count(DISTINCT (CASE WHEN days=1 AND login_times>0 THEN "nb_open_id" END))=0,0,
round(sum((CASE WHEN days<=2 AND payment>0 THEN payment END))*1.00/count(DISTINCT (CASE WHEN days=1 AND login_times>0 THEN "nb_open_id" END)),2)) "LTV2",

if(count(DISTINCT (CASE WHEN days=1 AND login_times>0 THEN "nb_open_id" END))=0,0,
round(sum((CASE WHEN days<=3 AND payment>0 THEN payment END))*1.00/count(DISTINCT (CASE WHEN days=1 AND login_times>0 THEN "nb_open_id" END)),2)) "LTV3",

if(count(DISTINCT (CASE WHEN days=1 AND login_times>0 THEN "nb_open_id" END))=0,0,
round(sum((CASE WHEN days<=4 AND payment>0 THEN payment END))*1.00/count(DISTINCT (CASE WHEN days=1 AND login_times>0 THEN "nb_open_id" END)),2)) "LTV4",

if(count(DISTINCT (CASE WHEN days=1 AND login_times>0 THEN "nb_open_id" END))=0,0,
round(sum((CASE WHEN days<=5 AND payment>0 THEN payment END))*1.00/count(DISTINCT (CASE WHEN days=1 AND login_times>0 THEN "nb_open_id" END)),2)) "LTV5",

if(count(DISTINCT (CASE WHEN days=1 AND login_times>0 THEN "nb_open_id" END))=0,0,
round(sum((CASE WHEN days<=6 AND payment>0 THEN payment END))*1.00/count(DISTINCT (CASE WHEN days=1 AND login_times>0 THEN "nb_open_id" END)),2)) "LTV6",

if(count(DISTINCT (CASE WHEN days=1 AND login_times>0 THEN "nb_open_id" END))=0,0,
round(sum((CASE WHEN days<=7 AND payment>0 THEN payment END))*1.00/count(DISTINCT (CASE WHEN days=1 AND login_times>0 THEN "nb_open_id" END)),2)) "LTV7",


if(count(DISTINCT (CASE WHEN days=1 AND pay_times>0 THEN "nb_open_id" END))=0,0,
round(sum((CASE WHEN days=1 AND pay_times>0 THEN pay_times END))*1.00/count(DISTINCT (CASE WHEN days=1 AND pay_times>0 THEN "nb_open_id" END)),2)) "D1人均付费次数",


--- sum((CASE WHEN days<=2 AND pay_times>0 THEN pay_times END)) "D2累计付费次数",
--- count(DISTINCT (CASE WHEN days<=2 AND pay_times>0 THEN "nb_open_id" END)) "D2累计付费人数",
if(count(DISTINCT (CASE WHEN days<=2 AND pay_times>0 THEN "nb_open_id" END))=0,0,
round(sum((CASE WHEN days<=2 AND pay_times>0 THEN pay_times END))*1.00/count(DISTINCT (CASE WHEN days<=2 AND pay_times>0 THEN "nb_open_id" END)),2)) "D2累计人均付费次数",



--- sum((CASE WHEN days<=3 AND pay_times>0 THEN pay_times END)) "D3累计付费次数",
--- count(DISTINCT (CASE WHEN days<=3 AND pay_times>0 THEN "nb_open_id" END)) "D3累计付费人数",
if(count(DISTINCT (CASE WHEN days<=3 AND pay_times>0 THEN "nb_open_id" END))=0,0,
round(sum((CASE WHEN days<=3 AND pay_times>0 THEN pay_times END))*1.00/count(DISTINCT (CASE WHEN days<=3 AND pay_times>0 THEN "nb_open_id" END)),2)) "D3累计人均付费次数",

--- sum((CASE WHEN days<=4 AND pay_times>0 THEN pay_times END)) "D4累计付费次数",
--- count(DISTINCT (CASE WHEN days<=4 AND pay_times>0 THEN "nb_open_id" END)) "D4累计付费人数",
if(count(DISTINCT (CASE WHEN days<=4 AND pay_times>0 THEN "nb_open_id" END))=0,0,
round(sum((CASE WHEN days<=4 AND pay_times>0 THEN pay_times END))*1.00/count(DISTINCT (CASE WHEN days<=4 AND pay_times>0 THEN "nb_open_id" END)),2)) "D4累计人均付费次数",


--- sum((CASE WHEN days<=5 AND pay_times>0 THEN pay_times END)) "D5累计付费次数",
--- count(DISTINCT (CASE WHEN days<=5 AND pay_times>0 THEN "nb_open_id" END)) "D5累计付费人数",
if(count(DISTINCT (CASE WHEN days<=5 AND pay_times>0 THEN "nb_open_id" END))=0,0,
round(sum((CASE WHEN days<=5 AND pay_times>0 THEN pay_times END))*1.00/count(DISTINCT (CASE WHEN days<=5 AND pay_times>0 THEN "nb_open_id" END)),2)) "D5累计人均付费次数",


--- sum((CASE WHEN days<=6 AND pay_times>0 THEN pay_times END)) "D6累计付费次数",
--- count(DISTINCT (CASE WHEN days<=6 AND pay_times>0 THEN "nb_open_id" END)) "D6累计付费人数",
if(count(DISTINCT (CASE WHEN days<=6 AND pay_times>0 THEN "nb_open_id" END))=0,0,
round(sum((CASE WHEN days<=6 AND pay_times>0 THEN pay_times END))*1.00/count(DISTINCT (CASE WHEN days<=6 AND pay_times>0 THEN "nb_open_id" END)),2)) "D6累计人均付费次数",


--- sum((CASE WHEN days<=7 AND pay_times>0 THEN pay_times END)) "D7累计付费次数",
--- count(DISTINCT (CASE WHEN days<=7 AND pay_times>0 THEN "nb_open_id" END)) "D7累计付费人数",
if(count(DISTINCT (CASE WHEN days<=7 AND pay_times>0 THEN "nb_open_id" END))=0,0,
round(sum((CASE WHEN days<=7 AND pay_times>0 THEN pay_times END))*1.00/count(DISTINCT (CASE WHEN days<=7 AND pay_times>0 THEN "nb_open_id" END)),2)) "D7累计人均付费次数"





FROM 
(
SELECT t_1."#account_id","nb_open_id","open_id", "ad_platform",openid_create_role,active_channel,"region_id"
,date_diff('day',date(openid_create_role),date("$part_date"))+1 days
,"$part_date",login_times,pay_times,payment

FROM 
(
SELECT "#account_id","$part_date"
,min(DISTINCT (CASE WHEN "$part_event" IN ('active_log','create_role','Login','in_out_log') THEN "#event_time" ELSE NULL END)) first_login_time
,count(DISTINCT (CASE WHEN "$part_event" IN ('active_log','create_role','Login','in_out_log') THEN "#event_time" ELSE NULL END)) login_times
,count(DISTINCT (CASE WHEN "$part_event"='pay_log' AND "payment_method"='现金购买' AND "payment">0 THEN "#event_time" ELSE NULL END)) pay_times
,sum((CASE WHEN "$part_event"='pay_log' AND "payment_method"='现金购买' AND "payment">0 THEN "payment" ELSE 0 END)) payment
FROM ta.v_event_51 WHERE "$part_event" IN ('active_log','create_role','Login','in_out_log','pay_log') 
AND "$part_date">='2026-11-16' AND domain='release'
GROUP BY "#account_id","$part_date"
) t_1
LEFT JOIN
(
SELECT 
"#account_id","nick_name","region_id","season"
,"nb_open_id","open_id" ,if("ad_platform" IS NULL,'自然量',"ad_platform") "ad_platform"
,"create_role_time" create_time
,min("create_role_time") over(partition by "nb_open_id") openid_create_role
,"channel_id" reg_channel
,FIRST_VALUE("channel_id") OVER(PARTITION BY "nb_open_id" ORDER BY "create_role_time")  active_channel

FROM ta.v_user_51   WHERE "domain"='release' AND create_role_time >= timestamp '2026-11-16 00:00:00' 
) t_2
ON t_1."#account_id"=t_2."#account_id"
WHERE  active_channel${Text:text2}
AND "ad_platform"${Text:text3} 
)
WHERE date(openid_create_role)${Time:time4} 
GROUP BY date(openid_create_role),"ad_platform","region_id"
ORDER BY date(openid_create_role) DESC,"ad_platform","region_id"
