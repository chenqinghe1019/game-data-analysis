SELECT "新增日期","ad_platform" "媒体平台","新增"
,cast(COALESCE(ROUND(CAST("2留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)   as varchar) || '%' "2留"
,cast(COALESCE(ROUND(CAST("3留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)   as varchar) || '%' "3留"
,cast(COALESCE(ROUND(CAST("4留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)   as varchar) || '%' "4留"
,cast(COALESCE(ROUND(CAST("5留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)   as varchar) || '%' "5留"
,cast(COALESCE(ROUND(CAST("6留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)   as varchar) || '%' "6留"
,cast(COALESCE(ROUND(CAST("7留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)   as varchar) || '%' "7留"
,cast(COALESCE(ROUND(CAST("8留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)   as varchar) || '%' "8留"
,cast(COALESCE(ROUND(CAST("9留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)   as varchar) || '%' "9留"
,cast(COALESCE(ROUND(CAST("10留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "10留"
,cast(COALESCE(ROUND(CAST("11留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "11留"
,cast(COALESCE(ROUND(CAST("12留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "12留"
,cast(COALESCE(ROUND(CAST("13留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "13留"
,cast(COALESCE(ROUND(CAST("14留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "14留"
,cast(COALESCE(ROUND(CAST("21留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "21留"
,cast(COALESCE(ROUND(CAST("30留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "30留"
,cast(COALESCE(ROUND(CAST("45留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "45留"
,cast(COALESCE(ROUND(CAST("60留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "60留"
,cast(COALESCE(ROUND(CAST("75留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "75留"
,cast(COALESCE(ROUND(CAST("90留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "90留"
,cast(COALESCE(ROUND(CAST("105留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0) as varchar) || '%' "105留"
,cast(COALESCE(ROUND(CAST("120留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0) as varchar) || '%' "120留"
,cast(COALESCE(ROUND(CAST("135留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0) as varchar) || '%' "135留"
,cast(COALESCE(ROUND(CAST("150留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0) as varchar) || '%' "150留"
,cast(COALESCE(ROUND(CAST("180留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0) as varchar) || '%' "180留"
,cast(COALESCE(ROUND(CAST("365留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0) as varchar) || '%' "365留"
FROM
(
SELECT date(openid_create_role) "新增日期","ad_platform"
,COUNT(DISTINCT CASE WHEN login_days=1 THEN "nb_open_id" END) "新增"
,COUNT(DISTINCT CASE WHEN login_days=2 THEN "nb_open_id" END) "2留人数"
,COUNT(DISTINCT CASE WHEN login_days=3 THEN "nb_open_id" END) "3留人数"
,COUNT(DISTINCT CASE WHEN login_days=4 THEN "nb_open_id" END) "4留人数"
,COUNT(DISTINCT CASE WHEN login_days=5 THEN "nb_open_id" END) "5留人数"
,COUNT(DISTINCT CASE WHEN login_days=6 THEN "nb_open_id" END) "6留人数"
,COUNT(DISTINCT CASE WHEN login_days=7 THEN "nb_open_id" END) "7留人数"
,COUNT(DISTINCT CASE WHEN login_days=8 THEN "nb_open_id" END) "8留人数"
,COUNT(DISTINCT CASE WHEN login_days=9 THEN "nb_open_id" END) "9留人数"
,COUNT(DISTINCT CASE WHEN login_days=10 THEN "nb_open_id" END) "10留人数"
,COUNT(DISTINCT CASE WHEN login_days=11 THEN "nb_open_id" END) "11留人数"
,COUNT(DISTINCT CASE WHEN login_days=12 THEN "nb_open_id" END) "12留人数"
,COUNT(DISTINCT CASE WHEN login_days=13 THEN "nb_open_id" END) "13留人数"
,COUNT(DISTINCT CASE WHEN login_days=14 THEN "nb_open_id" END) "14留人数"
,COUNT(DISTINCT CASE WHEN login_days=21 THEN "nb_open_id" END) "21留人数"
,COUNT(DISTINCT CASE WHEN login_days=30 THEN "nb_open_id" END) "30留人数"
,COUNT(DISTINCT CASE WHEN login_days=45 THEN "nb_open_id" END) "45留人数"
,COUNT(DISTINCT CASE WHEN login_days=60 THEN "nb_open_id" END) "60留人数"
,COUNT(DISTINCT CASE WHEN login_days=75 THEN "nb_open_id" END) "75留人数"
,COUNT(DISTINCT CASE WHEN login_days=90 THEN "nb_open_id" END) "90留人数"
,COUNT(DISTINCT CASE WHEN login_days=105 THEN "nb_open_id" END) "105留人数"
,COUNT(DISTINCT CASE WHEN login_days=120 THEN "nb_open_id" END) "120留人数"
,COUNT(DISTINCT CASE WHEN login_days=135 THEN "nb_open_id" END) "135留人数"
,COUNT(DISTINCT CASE WHEN login_days=150 THEN "nb_open_id" END) "150留人数"
,COUNT(DISTINCT CASE WHEN login_days=180 THEN "nb_open_id" END) "180留人数"
,COUNT(DISTINCT CASE WHEN login_days=365 THEN "nb_open_id" END) "365留人数"
FROM
(
SELECT "#account_id","system","region_id","reg_channel","nb_open_id","open_id",openid_create_role,active_channel,"ad_platform",logindate
,date_diff('day',date(openid_create_role),date(logindate))+1 login_days
FROM
(
SELECT s.*
,MAX(CASE WHEN is_pay=1 AND date(openid_create_role)=date(logindate) THEN 1 ELSE 0 END) OVER(PARTITION BY "nb_open_id") is_first_day_payer
FROM
(
SELECT e."#account_id",e."system",e.logindate,e.is_login,e.is_pay
,u."region_id",u."reg_channel",u."nb_open_id",u."open_id",u.openid_create_role,u.active_channel,u."ad_platform"
FROM
(
SELECT "#account_id","$part_date" logindate,if("$part_event"='pay_log',"system",NULL)"system"
,MAX(CASE WHEN "$part_event" in ('active_log','create_role','Login','in_out_log') THEN 1 ELSE 0 END) is_login
,MAX(CASE WHEN "$part_event"='pay_log' AND "payment">0 AND "payment_method"='现金购买' THEN 1 ELSE 0 END) is_pay
FROM ta.v_event_51
WHERE "$part_event" IN ('active_log','create_role','Login','in_out_log','pay_log') AND ${PartDate:date1}
GROUP BY "#account_id","$part_date",if("$part_event"='pay_log',"system",NULL)
) e
JOIN
(
SELECT "#account_id","nick_name","region_id","nb_open_id","open_id","domain","channel_id" reg_channel,"total_pay_amount"
,"create_role_time",min(("create_role_time")) over(partition by "nb_open_id") openid_create_role
,from_unixtime("latest_online_time") latest_online_time
,"channel_id",FIRST_VALUE("channel_id") OVER(PARTITION BY "nb_open_id" ORDER BY ("create_role_time")) active_channel
,if("ad_platform" IS NULL,'自然量',"ad_platform") "ad_platform"
FROM ta.v_user_51 
) u
ON e."#account_id"=u."#account_id"
) s
)
WHERE is_login=1 AND is_first_day_payer=1
)
WHERE  "ad_platform"${Text:text2} 
GROUP BY date(openid_create_role),"ad_platform"
)
WHERE date("新增日期") >=date('2026-11-16') AND date("新增日期") <=date(now())
ORDER BY "新增日期" DESC,"ad_platform"