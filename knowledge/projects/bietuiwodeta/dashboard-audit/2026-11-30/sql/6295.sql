SELECT "新增日期", "ad_platform"
,r_tier "R","新增"
,CAST(COALESCE(ROUND(CAST("2留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)   as varchar) || '%' "2留"
,CAST(COALESCE(ROUND(CAST("3留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)   as varchar) || '%' "3留"
,CAST(COALESCE(ROUND(CAST("4留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)   as varchar) || '%' "4留"
,CAST(COALESCE(ROUND(CAST("5留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)   as varchar) || '%' "5留"
,CAST(COALESCE(ROUND(CAST("6留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)   as varchar) || '%' "6留"
,CAST(COALESCE(ROUND(CAST("7留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)   as varchar) || '%' "7留"
,CAST(COALESCE(ROUND(CAST("8留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)   as varchar) || '%' "8留"
,CAST(COALESCE(ROUND(CAST("9留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)   as varchar) || '%' "9留"
,CAST(COALESCE(ROUND(CAST("10留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "10留"
,CAST(COALESCE(ROUND(CAST("11留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "11留"
,CAST(COALESCE(ROUND(CAST("12留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "12留"
,CAST(COALESCE(ROUND(CAST("13留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "13留"
,CAST(COALESCE(ROUND(CAST("14留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "14留"
,CAST(COALESCE(ROUND(CAST("21留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "21留"
,CAST(COALESCE(ROUND(CAST("30留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "30留"
,CAST(COALESCE(ROUND(CAST("45留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "45留"
,CAST(COALESCE(ROUND(CAST("60留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "60留"
,CAST(COALESCE(ROUND(CAST("75留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "75留"
,CAST(COALESCE(ROUND(CAST("90留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0)  as varchar) || '%' "90留"
,CAST(COALESCE(ROUND(CAST("120留人数" AS DOUBLE)*100/NULLIF("新增",0),2),0) as varchar) || '%' "120留"
FROM
(
SELECT date(openid_create_role) "新增日期", "ad_platform",r_tier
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
,COUNT(DISTINCT CASE WHEN login_days=120 THEN "nb_open_id" END) "120留人数"
FROM
(
SELECT "#account_id","nb_open_id",openid_create_role,ad_platform,active_channel,logindate
,date_diff('day',date(openid_create_role),date(logindate))+1 login_days
,CASE WHEN first_day_payment=0 OR first_day_payment IS NULL THEN 'a_free'
      WHEN first_day_payment<=6 THEN 'b_(0,6]'
      WHEN first_day_payment<=12 THEN 'c_(6,12]'
      WHEN first_day_payment<=18 THEN 'd_(12,18]'
      WHEN first_day_payment<=30 THEN 'e_(18,30]' 
      WHEN first_day_payment<=100 THEN 'f_(30,100]'
      WHEN first_day_payment<=300 THEN 'g_(100,300]'
      WHEN first_day_payment<=500 THEN 'h_(300,500]'
      WHEN first_day_payment<=1000 THEN 'i_(500,1000]'
      ELSE 'j_(1000,+)' END r_tier
FROM
(
SELECT s.*
,SUM(CASE WHEN is_login=1 AND date(openid_create_role)=date(logindate) THEN daily_payment ELSE 0 END) OVER(PARTITION BY "#account_id") first_day_payment
FROM
(
SELECT e."#account_id",e.logindate,e.is_login,e.daily_payment,u."nb_open_id",u.openid_create_role,u.ad_platform,u.active_channel
FROM
(
SELECT "#account_id","$part_date" logindate
,MAX(CASE WHEN "$part_event"='in_out_log' THEN 1 ELSE 0 END) is_login
,SUM(CASE WHEN "$part_event"='pay_log' AND "payment">0 AND "payment_method"='现金购买' THEN ("payment") ELSE 0 END) daily_payment
FROM ta.v_event_51
WHERE "$part_event" IN ('in_out_log','pay_log')
AND ${PartDate:date1}
GROUP BY "#account_id","$part_date"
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
WHERE is_login=1
)
WHERE openid_create_role>=timestamp '2025-10-16 09:45:00' 
GROUP BY date(openid_create_role), "ad_platform",r_tier
)
WHERE  "ad_platform"${Text:text2} 
ORDER BY "新增日期" DESC, "ad_platform",r_tier