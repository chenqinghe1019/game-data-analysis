SELECT a1."#account_id" "角色ID",
"nick_name" "角色名称",
reg_channel "创角渠道",

total_payment_real "角色历史累充rmb",
"region_id" "服务器ID",
create_time "创角时间",
last_event_time "最后时间",
date_diff('day',date(last_event_time),date((now()))) "流失天数",
"ad_platform" "媒体平台",
"fighting_power" "战力",


"nb_open_id" "星云聚合openID",
"open_id" "渠道openID",
sum(total_payment_real) over(partition by "nb_open_id") "账号历史累充rmb",
active_channel "首次激活渠道",
openid_create_role "账号首次出现时间",
max(last_event_time) over(partition by "nb_open_id")  "账号最后时间"


FROM 
(
SELECT "#account_id","nick_name","region_id","fighting_power"
,"nb_open_id","open_id" ,if("ad_platform" IS NULL,'自然量',"ad_platform") "ad_platform"
,from_unixtime("create_role_time") create_time
,min(from_unixtime("create_role_time")) over(partition by "nb_open_id") openid_create_role
,"channel_id" reg_channel
,FIRST_VALUE("channel_id") OVER(PARTITION BY "nb_open_id" ORDER BY from_unixtime("create_role_time"))  active_channel
,"latest_online_time" 
,date_diff('day',date(from_unixtime("latest_online_time")),date(now())) role_lost_days
,max("latest_online_time") OVER(PARTITION BY "nb_open_id" )  openid_latest_online_time
FROM ta.v_user_44   WHERE  "domain"='release' AND date(from_unixtime("create_role_time"))>=date('2026-06-01') 
) a1
LEFT JOIN 
(
SELECT "#account_id",sum("payment"/100) total_payment_real,max("#event_time") last_event_time
FROM ta.v_event_44 WHERE "$part_event" in ('ta_mg_show','ta_mg_hide','ta_app_start','ta_app_end','in_out_log','pay_log') AND "$part_date">='2026-06-01' AND "domain"='release' 
GROUP BY "#account_id"
) a2
ON a1."#account_id"=a2."#account_id"
WHERE a1."#account_id"${Text:text1} 
AND reg_channel${Number:number2} 
AND "region_id"${Number:number3} 
AND date(create_time)${Time:time4} 
ORDER BY total_payment_real DESC 