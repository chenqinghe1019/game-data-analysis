SELECT 
date(openid_create_role) "新增日期",
"ad_platform" "媒体平台",
count(DISTINCT if(login_days=1,"nb_open_id",NULL)) "新增",

round(sum(if(pay_days=1,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV1",
round(sum(if(pay_days<=2,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV2",
round(sum(if(pay_days<=3,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV3",
round(sum(if(pay_days<=4,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV4",
round(sum(if(pay_days<=5,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV5",
round(sum(if(pay_days<=6,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV6",
round(sum(if(pay_days<=7,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV7",
round(sum(if(pay_days<=8,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV8",
round(sum(if(pay_days<=9,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV9",
round(sum(if(pay_days<=10,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV10",
round(sum(if(pay_days<=11,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV11",
round(sum(if(pay_days<=12,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV12",
round(sum(if(pay_days<=13,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV13",
round(sum(if(pay_days<=14,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV14",
round(sum(if(pay_days<=21,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV21",
round(sum(if(pay_days<=30,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV30",
round(sum(if(pay_days<=45,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV45",
round(sum(if(pay_days<=60,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV60",
round(sum(if(pay_days<=75,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV75",
round(sum(if(pay_days<=90,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV90",
round(sum(if(pay_days<=105,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV105",
round(sum(if(pay_days<=120,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV120",
round(sum(if(pay_days<=135,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV135",
round(sum(if(pay_days<=150,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV150",
round(sum(if(pay_days<=180,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV180",
round(sum(if(pay_days<=210,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV210",
round(sum(if(pay_days<=240,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV240",
round(sum(if(pay_days<=270,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV270",
round(sum(if(pay_days<=300,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV300",
round(sum(if(pay_days<=330,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV330",
round(sum(if(pay_days<=360,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV360",
round(sum(if(pay_days<=10000,payment,0))*1.00/count(DISTINCT if(login_days=1,"nb_open_id",NULL)),2) "LTV终身"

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
 "ad_platform","domain"
FROM ta.v_user_44  WHERE  "domain"='release'
) t_4
ON t_3."#account_id"=t_4."#account_id"
WHERE "domain"='release' 
)
WHERE date_format(openid_create_role, '%Y-%m-%d %T:%M')>='2025-12-19 11:53'  ----- 限制事件时间
AND active_channel${Number:number4} 
AND "ad_platform"${Text:text3} 

GROUP BY date(openid_create_role),"ad_platform"
ORDER BY date(openid_create_role) DESC ,"ad_platform"