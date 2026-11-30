SELECT 
cumulative_payment_R
,if("map_id" IS NULL,10001,"map_id") map_id
,count(DISTINCT "nb_open_id") "账号数"
,count(if(battle_result in ('win'),"battle_uid",NULL)) "通关场次"
,count("battle_uid") "总场次"
,round(count(if(battle_result in ('win'),"battle_uid",NULL))*1.0000/count("battle_uid"),4) "通过率"

FROM 

(

SELECT t1."#account_id","nb_open_id","open_id", "ad_platform",openid_create_role,create_time,active_channel
,t1."$part_date",active_days
,login_times,online_time,payment,cumulative_payment
,(CASE 
    WHEN cumulative_payment=0 OR cumulative_payment IS NULL THEN 'a_free'
    WHEN cumulative_payment>0 AND cumulative_payment<=6 THEN 'b_(0,6]'
    WHEN cumulative_payment>6 AND cumulative_payment<=30 THEN 'c_(6,30]'
    WHEN cumulative_payment>30 AND cumulative_payment<=100 THEN 'd_(30,100]'
    WHEN cumulative_payment>100 AND cumulative_payment<=300 THEN 'e_(100,300]'
    WHEN cumulative_payment>300 AND cumulative_payment<=500 THEN 'f_(300,500]'
    WHEN cumulative_payment>500 AND cumulative_payment<=1000 THEN 'g_(500,1000]'
    WHEN cumulative_payment>1000 THEN 'h_(1000,+)'
END) cumulative_payment_R
,"map_id","battle_uid",power,battle_star_time,battle_end_time,if(battle_result IS NULL,'0',battle_result) battle_result,battle_time_s

FROM 
(
    SELECT a."#account_id","nb_open_id","open_id", "ad_platform",openid_create_role,create_time,active_channel
    ,"$part_date",date_diff('day',date(openid_create_role),date("$part_date")) active_days
    ,login_times,online_time,payment
    ,sum(payment) over(partition by a."#account_id" order by date_diff('day',date(openid_create_role),date("$part_date")) rows between unbounded preceding and current row) cumulative_payment
    
    FROM 
    (
        SELECT "#account_id","$part_date"
        ,count(DISTINCT (CASE WHEN "$part_event"='in_out_log' THEN "#event_time" ELSE NULL END)) login_times
        ,sum(DISTINCT (CASE WHEN "$part_event"='in_out_log' THEN cast("online_time" as double) ELSE NULL END)) online_time
        ,sum((CASE WHEN "$part_event"='pay_log' AND "payment">0 THEN ("payment"/100) ELSE 0 END)) payment
        FROM ta.v_event_44 WHERE "$part_event" in ('ta_app_start','ta_app_end','active_log','in_out_log','pay_log') AND ${PartDate:date1} 
        GROUP BY "#account_id","$part_date"
    ) a
    LEFT JOIN
    (
        SELECT 
        "#account_id","nick_name","region_id"-- ,"season"
        ,"nb_open_id","open_id","ad_platform"
        ,from_unixtime("create_role_time") create_time
        ,min(from_unixtime("create_role_time")) over(partition by "nb_open_id") openid_create_role
        ,"channel_id" reg_channel,FIRST_VALUE("channel_id") OVER(PARTITION BY "nb_open_id" ORDER BY from_unixtime("create_role_time"))  active_channel
        ,"#active_time","#reg_time"
        FROM ta.v_user_44   WHERE  "domain"='release' 
    ) b
    ON a."#account_id"=b."#account_id"
    WHERE "ad_platform"${Text:text1} 
    AND date(create_time)${Time:time2} 
    AND date_diff('day',date(openid_create_role),date("$part_date"))${Number:number3} 
) t1
LEFT JOIN 
(
    SELECT 
    "#account_id","$part_date","map_id","battle_uid"
    ,max("power") power
    ,max((CASE WHEN "$part_event"='battle_star' THEN "#event_time" END)) battle_star_time
    ,max((CASE WHEN "$part_event"='battle_result' THEN "#event_time" END)) battle_end_time
    ,max((CASE WHEN "$part_event"='battle_result' THEN "battle_result" END)) battle_result
    ,max((CASE WHEN "$part_event"='battle_result' THEN round(cast("battle_time" AS double),1) END)) battle_time_s
    FROM ta.v_event_44 
    WHERE "$part_event" in ('battle_star','battle_result') 
    AND ${PartDate:date1} AND "battle_type" in (20)
    GROUP BY  "#account_id","$part_date","map_id","battle_uid"
) t2
ON t1."#account_id"=t2."#account_id" AND t1."$part_date"=t2."$part_date"
)

GROUP BY cumulative_payment_R,if("map_id" IS NULL,10001,"map_id")