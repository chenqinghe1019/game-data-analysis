SELECT date(create_role_time) "新增时间"
,"ad_platform"
,count(DISTINCT "#account_id") "新增角色"
,round(sum(D1_payment)/count(DISTINCT "#account_id"),2) LTV1
,round(sum(D2_total_payment)/count(DISTINCT "#account_id"),2) LTV2
,round(sum(D3_total_payment)/count(DISTINCT "#account_id"),2) LTV3
,round(sum(D4_total_payment)/count(DISTINCT "#account_id"),2) LTV4
,round(sum(D5_total_payment)/count(DISTINCT "#account_id"),2) LTV5
,round(sum(D6_total_payment)/count(DISTINCT "#account_id"),2) LTV6
,round(sum(D7_total_payment)/count(DISTINCT "#account_id"),2) LTV7

,round(sum(D3_total_payment)/sum(D1_payment),2) "LTV3倍数"
,round(sum(D7_total_payment)/sum(D1_payment),2) "LTV7倍数"

,cast(round(count(DISTINCT (CASE WHEN D2_login_times>0 THEN "#account_id" END))*1.00*100/count(DISTINCT "#account_id"),2) as varchar) || '%' "D2留存"
,cast(round(count(DISTINCT (CASE WHEN D3_login_times>0 THEN "#account_id" END))*1.00*100/count(DISTINCT "#account_id"),2) as varchar) || '%' "D3留存"
,cast(round(count(DISTINCT (CASE WHEN D4_login_times>0 THEN "#account_id" END))*1.00*100/count(DISTINCT "#account_id"),2) as varchar) || '%' "D4留存"
,cast(round(count(DISTINCT (CASE WHEN D5_login_times>0 THEN "#account_id" END))*1.00*100/count(DISTINCT "#account_id"),2) as varchar) || '%' "D5留存"
,cast(round(count(DISTINCT (CASE WHEN D6_login_times>0 THEN "#account_id" END))*1.00*100/count(DISTINCT "#account_id"),2) as varchar) || '%' "D6留存"
,cast(round(count(DISTINCT (CASE WHEN D7_login_times>0 THEN "#account_id" END))*1.00*100/count(DISTINCT "#account_id"),2) as varchar) || '%' "D7留存"

FROM 
(
SELECT "#account_id","nick_name","region_id",create_role_time,openid_create_role,reg_channel,"ad_platform"
,(CASE 
    WHEN sum (CASE WHEN days=0 THEN payment ELSE 0 END)=0   OR  sum (CASE WHEN days=0 THEN payment ELSE 0 END) IS NULL THEN 'a_free' 
    WHEN sum (CASE WHEN days=0 THEN payment ELSE 0 END)>0   AND sum (CASE WHEN days=0 THEN payment ELSE 0 END)<=6      THEN 'b_(0,6]'
    WHEN sum (CASE WHEN days=0 THEN payment ELSE 0 END)>6   AND sum (CASE WHEN days=0 THEN payment ELSE 0 END)<=30     THEN 'c_(6,30]'
    WHEN sum (CASE WHEN days=0 THEN payment ELSE 0 END)>30  AND sum (CASE WHEN days=0 THEN payment ELSE 0 END)<=100    THEN 'd_(30,100]'
    WHEN sum (CASE WHEN days=0 THEN payment ELSE 0 END)>100 AND sum (CASE WHEN days=0 THEN payment ELSE 0 END)<=300    THEN 'e_(100,300]'
    WHEN sum (CASE WHEN days=0 THEN payment ELSE 0 END)>300 AND sum (CASE WHEN days=0 THEN payment ELSE 0 END)<=500    THEN 'f_(300,500]'
    WHEN sum (CASE WHEN days=0 THEN payment ELSE 0 END)>500 AND sum (CASE WHEN days=0 THEN payment ELSE 0 END)<=1000   THEN 'g_(500,1000]'
    WHEN sum (CASE WHEN days=0 THEN payment ELSE 0 END)>1000 THEN 'h_(1000,+)'
END) D1_payment_R
,sum(payment) total_payment
,(CASE 
    WHEN sum(payment)=0   OR  sum(payment) IS NULL THEN 'a_free' 
    WHEN sum(payment)>0   AND sum(payment)<=6      THEN 'b_(0,6]'
    WHEN sum(payment)>6   AND sum(payment)<=30     THEN 'c_(6,30]'
    WHEN sum(payment)>30  AND sum(payment)<=100    THEN 'd_(30,100]'
    WHEN sum(payment)>100 AND sum(payment)<=300    THEN 'e_(100,300]'
    WHEN sum(payment)>300 AND sum(payment)<=500    THEN 'f_(300,500]'
    WHEN sum(payment)>500 AND sum(payment)<=1000   THEN 'g_(500,1000]'
    WHEN sum(payment)>1000 THEN 'h_(1000,+)'
END) total_payment_R



,sum (CASE WHEN days=0 THEN login_times ELSE 0 END) D1_login_times
,sum (CASE WHEN days=0 THEN payment ELSE 0 END) D1_payment

,sum (CASE WHEN days=1 THEN login_times ELSE 0 END) D2_login_times
,sum (CASE WHEN days=1 THEN payment ELSE 0 END) D2_payment
,sum (CASE WHEN days<=1 THEN payment ELSE 0 END) D2_total_payment

,sum (CASE WHEN days=2 THEN login_times ELSE 0 END) D3_login_times
,sum (CASE WHEN days=2 THEN payment ELSE 0 END) D3_payment
,sum (CASE WHEN days<=2 THEN payment ELSE 0 END) D3_total_payment

,sum (CASE WHEN days=3 THEN login_times ELSE 0 END) D4_login_times
,sum (CASE WHEN days=3 THEN payment ELSE 0 END) D4_payment
,sum (CASE WHEN days<=3 THEN payment ELSE 0 END) D4_total_payment

,sum (CASE WHEN days=4 THEN login_times ELSE 0 END) D5_login_times
,sum (CASE WHEN days=4 THEN payment ELSE 0 END) D5_payment
,sum (CASE WHEN days<=4 THEN payment ELSE 0 END) D5_total_payment

,sum (CASE WHEN days=5 THEN login_times ELSE 0 END) D6_login_times
,sum (CASE WHEN days=5 THEN payment ELSE 0 END) D6_payment
,sum (CASE WHEN days<=5 THEN payment ELSE 0 END) D6_total_payment

,sum (CASE WHEN days=6 THEN login_times ELSE 0 END) D7_login_times
,sum (CASE WHEN days=6 THEN payment ELSE 0 END) D7_payment
,sum (CASE WHEN days<=6 THEN payment ELSE 0 END) D7_total_payment

FROM 
(
SELECT a."#account_id","nick_name","region_id",create_role_time,openid_create_role,reg_channel,"ad_platform","$part_date",date_diff('day',date(create_role_time),date("$part_date")) days
,sum(login_times) login_times
,sum(online_time) online_time
,sum(payment) payment

FROM 
(
    SELECT "#account_id","$part_date",count(DISTINCT "#event_time") login_times,sum(online_time) online_time,sum(("payment"/100)) payment
    FROM ta.v_event_41 WHERE "$part_event" in ('ta_app_start','ta_app_end','active_log','in_out_log','pay_log')  
    AND ${PartDate:date1}  AND "domain"='release'
    GROUP BY "#account_id","$part_date"
) a
LEFT JOIN 
(
    SELECT "#account_id","nick_name","region_id",date(("create_role_time")) create_role_time,"channel_id" reg_channel
    ,"nb_open_id","open_id",date(min(("create_role_time")) over(partition by "nb_open_id")) openid_create_role
    ,FIRST_VALUE("channel_id") OVER(PARTITION BY "nb_open_id" ORDER BY ("create_role_time"))  active_channel
    ,"ad_platform"
    FROM ta.v_user_41   WHERE  "domain"='release' 
) b
ON a."#account_id"=b."#account_id"
WHERE date_diff('day',date(create_role_time),date("$part_date"))>=0
AND date_diff('day',date(create_role_time),date("$part_date"))<7 
AND "ad_platform"${Text:text2} --- AND "#account_id"='uAiA7KwzJsZZWY'
AND date(create_role_time)${Time:time3}
GROUP BY a."#account_id","nick_name","region_id",create_role_time,openid_create_role,reg_channel,"ad_platform","$part_date",date_diff('day',date(create_role_time),date("$part_date"))
)
GROUP BY "#account_id","nick_name","region_id",create_role_time,openid_create_role,reg_channel,"ad_platform"
)
WHERE create_role_time=openid_create_role
GROUP BY date(create_role_time),"ad_platform"
ORDER BY date(create_role_time) DESC ,"ad_platform"