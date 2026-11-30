
SELECT c."#account_id",create_time,"latest_online_time",create_lost_days,firstday_payment,firstday_payment_R
,"$part_date",daily_online_time_s
FROM 
(
SELECT a."#account_id",create_time,"latest_online_time",date_diff('day',date(create_time),date("latest_online_time")) create_lost_days
,"$part_date",daily_online_time_s

FROM 
(
SELECT "#account_id","$part_date",max("online_time") daily_online_time_s
FROM ta.v_event_41 WHERE "$part_event" in ('in_out_log') AND ${PartDate:date1} 
GROUP BY "#account_id","$part_date"
) a
LEFT join
(
SELECT "#account_id","nick_name","region_id","open_id","nb_open_id",
"create_role_time" create_time,
min("create_role_time") over(partition by "nb_open_id") openid_create_role,
"channel_id" reg_channel,
FIRST_VALUE("channel_id") OVER(PARTITION BY "nb_open_id" ORDER BY "create_role_time")  active_channel,
"latest_online_time",
if("ad_platform" IS NULL,'自然量',"ad_platform") "ad_platform","domain"
FROM ta.v_user_41  WHERE  "domain"='release'
) b
ON a."#account_id"=b."#account_id"
) c
LEFT JOIN 
(
SELECT "#varchar_id","tag_value_num" firstday_payment,
(CASE 
    WHEN "tag_value_num">=1 AND "tag_value_num"<7 THEN 'a_[1,7)'
    WHEN "tag_value_num">=7 AND "tag_value_num"<101 THEN 'b_[7,101)'
    WHEN "tag_value_num">=101 AND "tag_value_num"<301 THEN 'c_[101,301)'
    WHEN "tag_value_num">=301 AND "tag_value_num"<501 THEN 'd_[301,501)'
    WHEN "tag_value_num">=501 AND "tag_value_num"<1001 THEN 'e_[501,1001)'
END) firstday_payment_R
FROM user_result_cluster_41 WHERE "cluster_name"='tag_20251223_2'
) d
ON c."#account_id"=d."#varchar_id"

WHERE  date(create_time)${Time:time1} 