SELECT 
date(openid_create_role) "新增日期",
"ad_platform" "媒体平台",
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
if( (count(distinct if(login_days=105,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=105,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "105留",
cast(
if( (count(distinct if(login_days=120,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=120,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "120留",
cast(
if( (count(distinct if(login_days=135,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=135,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "135留",
cast(
if( (count(distinct if(login_days=150,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=150,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "150留",
cast(
if( (count(distinct if(login_days=180,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=180,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "180留",
cast(
if( (count(distinct if(login_days=365,"nb_open_id",null))=0 or count(DISTINCT if(login_days=1,"nb_open_id",NULL))=0 ),0,
count(distinct if(login_days=365,"nb_open_id",null))*1.00*100/count(DISTINCT if(login_days=1,"nb_open_id",NULL)) )as varchar )||'%' "365留"




FROM 
(
SELECT 

t_3."#account_id","region_id",reg_channel,"ad_platform",
"nb_open_id","open_id",openid_create_role,active_channel,
"system",logindate,paydate,payment,
date_diff('day',date(openid_create_role),date(logindate))+1 login_days,
date_diff('day',date(openid_create_role),date(paydate))+1 pay_days

FROM 

(
SELECT "system",t_1. "#account_id",logindate,paydate,payment
FROM 
(
SELECT "#account_id","$part_event","$part_date" logindate,count(1) logintimes
FROM ta.v_event_41 WHERE "$part_event" in ('in_out_log') 
AND "$part_date">='2025-10-16' AND  date_format("#event_time", '%Y-%m-%d %T:%M')>='2025-10-16 09:45'  ----- 限制事件时间
AND date("$part_date")<=date(${Variable1} )
GROUP BY "#account_id","$part_event","$part_date"
) t_1
LEFT JOIN 
(
SELECT "system","#account_id","$part_event","$part_date" paydate,("payment"/100) payment
FROM ta.v_event_41 WHERE "$part_event" in ('pay_log') 
AND "$part_date">='2025-10-16' AND  date_format("#event_time", '%Y-%m-%d %T:%M')>='2025-10-16 09:45'  ----- 限制事件时间
AND date("$part_date")<=date(${Variable1} )
AND "payment">0 AND "pay_result"=1
) t_2
ON t_1."#account_id"=t_2."#account_id" AND t_1.logindate=t_2.paydate
) t_3
LEFT JOIN 
(
SELECT 
"#account_id","nick_name","region_id","season"
,"nb_open_id","open_id" ,"ad_platform"
,"create_role_time" create_time
,min("create_role_time") over(partition by "nb_open_id") openid_create_role
,"channel_id" reg_channel
,FIRST_VALUE("channel_id") OVER(PARTITION BY "nb_open_id" ORDER BY "create_role_time")  active_channel
,"#active_time","#reg_time","latest_online_time"
FROM ta.v_user_41   WHERE  "domain"='release' 
) t_4
ON t_3."#account_id"=t_4."#account_id"
WHERE t_3."#account_id" IN (
                        SELECT a."#account_id"
                        FROM 
                        (
                        SELECT "system","#account_id","$part_event","$part_date" paydate,("payment"/100) payment
                        FROM ta.v_event_41 WHERE "$part_event" in ('pay_log') 
                        AND "$part_date">='2025-10-16' AND  date_format("#event_time", '%Y-%m-%d %T:%M')>='2025-10-16 09:45'  ----- 限制事件时间
                        AND date("$part_date")<=date(${Variable1} )
                        AND "payment">0 AND "pay_result"=1
                        ) a
                        LEFT JOIN 
                        (
                        SELECT 
                        "#account_id","nb_open_id",min("create_role_time") over(partition by "nb_open_id") openid_create_role
                        FROM ta.v_user_41   WHERE  "domain"='release' 
                        ) b
                        ON a."#account_id"=b."#account_id"
                        WHERE date (openid_create_role)=date(paydate)
                    )
)
WHERE date_format(openid_create_role, '%Y-%m-%d %T:%M')>='2025-10-16 09:45'  ----- 限制事件时间 
AND active_channel${Number:number5} 
AND "ad_platform"${Text:text4} 
GROUP BY date(openid_create_role),"ad_platform"
ORDER BY date(openid_create_role) DESC ,"ad_platform"