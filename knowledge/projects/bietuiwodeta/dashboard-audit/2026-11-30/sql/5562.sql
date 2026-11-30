SELECT "channel_id","$part_date"
,COALESCE("区间排序",0) "区间排序"
,COALESCE("在线时长区间",'汇总') "在线时长区间"
,COUNT(DISTINCT "#account_id") "角色数"
,ROUND(SUM("每日在线时长（分钟）"),2) "总在线时长（分钟）"
,ROUND(AVG("每日在线时长（分钟）"),2) "平均每日在线时长（分钟）"
FROM
(
SELECT "#account_id","channel_id","$part_date",days,"每日在线时长（分钟）"
,CASE WHEN "每日在线时长（分钟）"=0 THEN '0分钟'
      WHEN "每日在线时长（分钟）"<=10 THEN '0-10分钟'
      WHEN "每日在线时长（分钟）"<=30 THEN '10-30分钟'
      WHEN "每日在线时长（分钟）"<=60 THEN '30-60分钟'
      WHEN "每日在线时长（分钟）"<=120 THEN '1-2小时'
      WHEN "每日在线时长（分钟）"<=180 THEN '2-3小时'
      WHEN "每日在线时长（分钟）"<=300 THEN '3-5小时'
      ELSE '5小时以上' END "在线时长区间"
,CASE WHEN "每日在线时长（分钟）"=0 THEN 0
      WHEN "每日在线时长（分钟）"<=10 THEN 1
      WHEN "每日在线时长（分钟）"<=30 THEN 2
      WHEN "每日在线时长（分钟）"<=60 THEN 3
      WHEN "每日在线时长（分钟）"<=120 THEN 4
      WHEN "每日在线时长（分钟）"<=180 THEN 5
      WHEN "每日在线时长（分钟）"<=300 THEN 6
      ELSE 7 END "区间排序"
FROM
(
SELECT a."#account_id",a."channel_id",b."$part_date"
,date_diff('day',date(a."create_role_time"),date(b."$part_date")) days
,ROUND(b.online_seconds/60,2) "每日在线时长（分钟）"
FROM
(
SELECT "#account_id","nick_name","region_id","nb_open_id","open_id","domain","total_pay_amount"
,"create_role_time",MIN("create_role_time") OVER(PARTITION BY "nb_open_id") openid_create_role
,"latest_login_time","latest_online_time"
,"channel_id",FIRST_VALUE("channel_id") OVER(PARTITION BY "nb_open_id" ORDER BY "create_role_time") active_channel
FROM ta.v_user_51
) a
JOIN
(
SELECT "#account_id","$part_date"
,SUM(COALESCE(CAST("online_time" AS DOUBLE),0)) online_seconds
FROM ta.v_event_51
WHERE "$part_event"='in_out_log' AND ${PartDate:date1}
GROUP BY "#account_id","$part_date"
) b
ON a."#account_id"=b."#account_id"
WHERE date(a."create_role_time")${Time:time2}
)
WHERE days${Number:number3}
)
GROUP BY GROUPING SETS
(
("channel_id","$part_date","区间排序","在线时长区间")
,("channel_id","$part_date")
)
ORDER BY "channel_id","$part_date","区间排序"