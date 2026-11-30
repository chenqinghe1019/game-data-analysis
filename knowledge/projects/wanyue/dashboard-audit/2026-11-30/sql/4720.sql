SELECT 
date(openid_create_role) "新增日期","ad_platform" "媒体",
(CASE 
WHEN first_payment=0 OR first_payment IS NULL THEN 'a_free'
WHEN first_payment>0 AND  first_payment<=6   THEN 'b_(0,6]'
WHEN first_payment>6 AND  first_payment<=30   THEN 'c_(6,30]'
WHEN first_payment>30 AND  first_payment<=100   THEN 'd_(30,100]'
WHEN first_payment>100 AND  first_payment<=300   THEN 'e_(100,300]'
WHEN first_payment>300 AND  first_payment<=500   THEN 'f_(300,500]'
WHEN first_payment>500 AND  first_payment<=1000   THEN 'g_(500,1000]'
WHEN first_payment>1000 THEN 'h_(1000,+)' 
END ) R,
count(DISTINCT if(login_days=1,"nb_open_id",NULL)) "新增",
sum(if(pay_days=1,payment,0)) "累充1",
sum(if(pay_days<=2,payment,0)) "累充2",
sum(if(pay_days<=3,payment,0)) "累充3",
sum(if(pay_days<=4,payment,0)) "累充4",
sum(if(pay_days<=5,payment,0)) "累充5",
sum(if(pay_days<=6,payment,0)) "累充6",
sum(if(pay_days<=7,payment,0)) "累充7",
sum(if(pay_days<=8,payment,0)) "累充8",
sum(if(pay_days<=9,payment,0)) "累充9",
sum(if(pay_days<=10,payment,0)) "累充10",
sum(if(pay_days<=11,payment,0)) "累充11",
sum(if(pay_days<=12,payment,0)) "累充12",
sum(if(pay_days<=13,payment,0)) "累充13",
sum(if(pay_days<=14,payment,0)) "累充14",
sum(if(pay_days<=21,payment,0)) "累充21",
sum(if(pay_days<=30,payment,0)) "累充30",
sum(if(pay_days<=45,payment,0)) "累充45",
sum(if(pay_days<=60,payment,0)) "累充60",
sum(if(pay_days<=75,payment,0)) "累充75",
sum(if(pay_days<=90,payment,0)) "累充90",
sum(if(pay_days<=105,payment,0)) "累充105",
sum(if(pay_days<=120,payment,0)) "累充120",
sum(if(pay_days<=135,payment,0)) "累充135",
sum(if(pay_days<=150,payment,0)) "累充150",
sum(if(pay_days<=180,payment,0)) "累充180",
sum(if(pay_days<=210,payment,0)) "累充210",
sum(if(pay_days<=240,payment,0)) "累充240",
sum(if(pay_days<=270,payment,0)) "累充270",
sum(if(pay_days<=300,payment,0)) "累充300",
sum(if(pay_days<=330,payment,0)) "累充330",
sum(if(pay_days<=360,payment,0)) "累充360",
sum(if(pay_days<=10000,payment,0)) "累充终身"

FROM 
(
SELECT 
"#account_id","nick_name","region_id","open_id","nb_open_id",active_channel,openid_create_role,"ad_platform","system",logindate,paydate
,login_days,pay_days,payment
,sum(if(pay_days=1,payment,0)) over(partition by "#account_id") first_payment
FROM 
(
SELECT t_3."#account_id","nick_name","region_id","open_id","nb_open_id",active_channel,openid_create_role,"ad_platform",
"system",logindate,paydate,
date_diff('day',date(openid_create_role),date(logindate))+1 login_days,
date_diff('day',date(openid_create_role),date(paydate))+1 pay_days
,payment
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

)
GROUP BY date(openid_create_role),"ad_platform",
(CASE 
WHEN first_payment=0 OR first_payment IS NULL THEN 'a_free'
WHEN first_payment>0 AND  first_payment<=6   THEN 'b_(0,6]'
WHEN first_payment>6 AND  first_payment<=30   THEN 'c_(6,30]'
WHEN first_payment>30 AND  first_payment<=100   THEN 'd_(30,100]'
WHEN first_payment>100 AND  first_payment<=300   THEN 'e_(100,300]'
WHEN first_payment>300 AND  first_payment<=500   THEN 'f_(300,500]'
WHEN first_payment>500 AND  first_payment<=1000   THEN 'g_(500,1000]'
WHEN first_payment>1000 THEN 'h_(1000,+)' 
END )

ORDER BY date(openid_create_role) DESC,"ad_platform",
(CASE 
WHEN first_payment=0 OR first_payment IS NULL THEN 'a_free'
WHEN first_payment>0 AND  first_payment<=6   THEN 'b_(0,6]'
WHEN first_payment>6 AND  first_payment<=30   THEN 'c_(6,30]'
WHEN first_payment>30 AND  first_payment<=100   THEN 'd_(30,100]'
WHEN first_payment>100 AND  first_payment<=300   THEN 'e_(100,300]'
WHEN first_payment>300 AND  first_payment<=500   THEN 'f_(300,500]'
WHEN first_payment>500 AND  first_payment<=1000   THEN 'g_(500,1000]'
WHEN first_payment>1000 THEN 'h_(1000,+)' 
END )