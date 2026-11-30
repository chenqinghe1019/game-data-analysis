SELECT 
date(openid_create_role) "新增日期",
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
cast(
if( (count(distinct if(login_days=2,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=2,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "2留",
cast(
if( (count(distinct if(login_days=3,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=3,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "3留",
cast(
if( (count(distinct if(login_days=4,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=4,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "4留",
cast(
if( (count(distinct if(login_days=5,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=5,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "5留",
cast(
if( (count(distinct if(login_days=6,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=6,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "6留",
cast(
if( (count(distinct if(login_days=7,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=7,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "7留",
cast(
if( (count(distinct if(login_days=8,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=8,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "8留",
cast(
if( (count(distinct if(login_days=9,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=9,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "9留",
cast(
if( (count(distinct if(login_days=10,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=10,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "10留",
cast(
if( (count(distinct if(login_days=11,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=11,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "11留",
cast(
if( (count(distinct if(login_days=12,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=12,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "12留",
cast(
if( (count(distinct if(login_days=13,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=13,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "13留",

cast(
if( (count(distinct if(login_days=14,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=14,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "14留",
cast(
if( (count(distinct if(login_days=21,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=21,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "21留",
cast(
if( (count(distinct if(login_days=30,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=30,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "30留",
cast(
if( (count(distinct if(login_days=45,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=45,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "45留",
cast(
if( (count(distinct if(login_days=60,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=60,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "60留",
cast(
if( (count(distinct if(login_days=75,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=75,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "75留",
cast(
if( (count(distinct if(login_days=90,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=90,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "90留",
cast(
if( (count(distinct if(login_days=120,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=120,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "120留"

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
,sum(payment) payment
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

GROUP BY t_3."#account_id","nick_name","region_id","open_id","nb_open_id",active_channel,openid_create_role,"ad_platform","system",logindate,paydate,
date_diff('day',date(openid_create_role),date(logindate))+1,date_diff('day',date(openid_create_role),date(paydate))+1
)

WHERE date_format(openid_create_role, '%Y-%m-%d %T:%M')>='2026-06-01 00:00:00'  ----- 限制事件时间 
AND active_channel${Number:number4} 
AND "ad_platform"${Text:text3} 

)
GROUP BY date(openid_create_role),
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

ORDER BY date(openid_create_role) DESC,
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