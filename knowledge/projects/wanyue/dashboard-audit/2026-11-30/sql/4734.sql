
SELECT t_1."#account_id","nick_name","region_id",create_role_time,openid_create_role,reg_channel,"ad_platform",last_logintime,D1_payment
,(CASE 
    WHEN D1_payment=0 OR    D1_payment IS NULL THEN 'a_free'
    WHEN D1_payment>0 AND   D1_payment<=6 THEN 'b_(0,6]'
    WHEN D1_payment>6 AND   D1_payment<=30 THEN 'c_(6,30]'
    WHEN D1_payment>30 AND  D1_payment<=100 THEN 'd_(30,100]'
    WHEN D1_payment>100 AND D1_payment<=300 THEN 'e_(100,300]'
    WHEN D1_payment>300 AND D1_payment<=500 THEN 'f_(300,500]'
    WHEN D1_payment>500 AND D1_payment<=1000 THEN 'g_(500,1000]'
    WHEN D1_payment>1000 THEN 'h_(1000,+)'
END) D1_payment_R
,date_diff('day',date(create_role_time),date("$part_date")) active_days
,"$part_date","#event_time","$part_event","change_reason","battle_result",paixu_desc
,D1_login_times,D2_login_times,D3_login_times,D4_login_times,D5_login_times,D6_login_times,D7_login_times

FROM 
(
    SELECT "#account_id","nick_name","region_id",create_role_time,openid_create_role,reg_channel,"ad_platform"
    ,sum (CASE WHEN days<=6 THEN payment ELSE 0 END) D7_total_payment
    ,max(last_logintime) last_logintime
    
    ,sum (CASE WHEN days=0 THEN login_times ELSE 0 END) D1_login_times
    ,sum (CASE WHEN days=1 THEN login_times ELSE 0 END) D2_login_times
    ,sum (CASE WHEN days=2 THEN login_times ELSE 0 END) D3_login_times
    ,sum (CASE WHEN days=3 THEN login_times ELSE 0 END) D4_login_times
    ,sum (CASE WHEN days=4 THEN login_times ELSE 0 END) D5_login_times
    ,sum (CASE WHEN days=5 THEN login_times ELSE 0 END) D6_login_times
    ,sum (CASE WHEN days=6 THEN login_times ELSE 0 END) D7_login_times
    
    ,sum (CASE WHEN days=0 THEN payment ELSE 0 END) D1_payment
    ,sum (CASE WHEN days=1 THEN payment ELSE 0 END) D2_payment
    ,sum (CASE WHEN days=2 THEN payment ELSE 0 END) D3_payment
    ,sum (CASE WHEN days=3 THEN payment ELSE 0 END) D4_payment
    ,sum (CASE WHEN days=4 THEN payment ELSE 0 END) D5_payment
    ,sum (CASE WHEN days=5 THEN payment ELSE 0 END) D6_payment
    ,sum (CASE WHEN days=6 THEN payment ELSE 0 END) D7_payment
    
    
    FROM 
    (
    SELECT a."#account_id","nick_name","region_id",create_role_time,openid_create_role,reg_channel,"ad_platform"
    ,date_diff('day',date(create_role_time),date("$part_date")) days,"$part_date",login_times,payment,last_logintime
    FROM 
    (
        SELECT "#account_id","$part_date",count(DISTINCT "#event_time") login_times,sum(("payment"/100)) payment,max("#event_time") last_logintime
        FROM ta.v_event_44 WHERE "$part_event" in ('ta_mg_show','active_log','in_out_log','pay_log')  
        AND ${PartDate:date1}  
        GROUP BY "#account_id","$part_date"
    ) a
    LEFT JOIN 
    (
        SELECT "#account_id","nick_name","region_id","open_id","nb_open_id",
        from_unixtime("create_role_time") create_role_time,
        min(from_unixtime("create_role_time")) over(partition by "nb_open_id") openid_create_role,
        "channel_id" reg_channel,
        FIRST_VALUE("channel_id") OVER(PARTITION BY "nb_open_id" ORDER BY from_unixtime("create_role_time"))  active_channel,
        "latest_online_time",
        if("ad_platform" IS NULL,'自然量',"ad_platform") "ad_platform","domain"
        FROM ta.v_user_44  WHERE  "domain"='release'
    ) b
    ON a."#account_id"=b."#account_id"
    )
    WHERE "ad_platform"${Text:text2} 
    GROUP BY "#account_id","nick_name","region_id",create_role_time,openid_create_role,reg_channel,"ad_platform"
) t_1  ----------- 用户信息&活跃、付费情况
LEFT JOIN 
(
    SELECT "#account_id","$part_event","$part_date","#event_time","change_reason","battle_result"
    ,row_number() over(partition by "#account_id" ORDER BY "#event_time") paixu
    ,row_number() over(partition by "#account_id" ORDER BY "#event_time" DESC) paixu_desc
    FROM ta.v_event_44 WHERE ${PartDate:date1}  
    AND "$part_event" NOT IN ('in_out_log','online_log','pieces_log','gift_log','item_log','money_log','quest_log','force_change_log','ta_app_crash','ta_app_install','ta_scene_loaded','ta_scene_unloaded','ta_app_start','ta_app_end','pay_coupon_log','ta_mg_hide','ta_mg_show','rank_log','change_power_log','mission_finish_log')
) t_2 -------------- 付费
ON t_1."#account_id"=t_2."#account_id"
WHERE paixu_desc<=10
AND date(openid_create_role)${Time:time10} 
${Variable11} 
AND D1_payment${Number:number9} 
AND date_diff('day',date(create_role_time),date("$part_date"))${Number:number6} 