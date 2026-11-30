SELECT cumulative_payment_R,active_days
,count(DISTINCT "#account_id") "活跃角色数"
,count(DISTINCT if("战斗场次">0,"#account_id",NULL)) "战斗角色数"
,sum("战斗场次") "战斗场次"
,round(sum("战斗场次")*1.00/count(DISTINCT if("战斗场次">0,"#account_id",NULL)),2) "人均战斗场次"


FROM 

(
SELECT "#account_id","region_id",date(create_role_time) create_role_time,cumulative_payment_R,active_days
,count(DISTINCT "battle_uid") "战斗场次"

FROM 


(
SELECT 
t_1."#account_id","nick_name","region_id",create_role_time,reg_channel,"ad_platform",last_logintime
,active_days,daily_payment,cumulative_payment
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
,"$part_date","map_id","battle_uid",power,battle_start_time,battle_end_time,battle_result,battle_time_s
,row_number() over(partition by  t_1."#account_id" ORDER BY if(battle_start_time IS NULL,battle_end_time,battle_start_time) DESC) paixu_desc
FROM 
(    
    SELECT 
    "#account_id","nick_name","region_id",create_role_time,reg_channel,"ad_platform",days active_days
    ,if(sum(login_times)>0,1,0) is_login-- 当天是否登录
    ,sum(login_times) login_times-- 当天登录次数
    ,sum(online_time) online_time -- 当天在线时长
    ,sum(payment) daily_payment -- 当天付费金额
    ,sum(sum(payment)) over(partition by "#account_id" order by days rows between unbounded preceding and current row) cumulative_payment -- 截至当天累计付费金额
    ,max(last_logintime) last_logintime

    FROM     

    (
        SELECT 
        a."#account_id","nick_name","region_id",create_role_time,reg_channel,"ad_platform"
        ,date_diff('day',date(create_role_time),date("$part_date")) days,"$part_date"
        ,login_times,online_time,payment,last_logintime

        FROM     
        ( 
            SELECT 
            "#account_id","$part_date"
            ,count(DISTINCT "#event_time") login_times
            ,sum("online_time") online_time
            ,sum(("payment"/100)) payment
            ,max("#event_time") last_logintime

            FROM ta.v_event_44 
            WHERE "$part_event" in ('ta_app_start','ta_app_end','active_log','log_in_out','pay_log')  
            AND ${PartDate:date1}  AND "domain"='release'
            GROUP BY "#account_id","$part_date"
        ) a

        LEFT JOIN 

        (
            SELECT 
            "#account_id","nick_name","region_id","channel_id" reg_channel
            ,(from_unixtime("create_role_time")) create_role_time
            ,"nb_open_id","open_id"
            ,date(min((from_unixtime("create_role_time"))) over(partition by if("open_id" IS NULL,"nb_open_id","open_id"))) openid_create_role
            ,FIRST_VALUE("channel_id") OVER(PARTITION BY if("open_id" IS NULL,"nb_open_id","open_id") ORDER BY from_unixtime("create_role_time")) active_channel
            ,"ad_platform"
            FROM ta.v_user_44   
            WHERE "domain"='release'
        ) b

        ON a."#account_id"=b."#account_id"
    )
    WHERE "ad_platform"${Text:text2} 
    AND days>=0 AND days<=6
    GROUP BY "#account_id","nick_name","region_id",create_role_time,reg_channel,"ad_platform",days
) t_1  ----------- 用户每天活跃、付费、累计付费情况

LEFT JOIN 

(
    SELECT 
    "#account_id","$part_date","map_id","battle_uid"
    ,max("power") power
    ,max((CASE WHEN "$part_event"='battle_star' THEN "#event_time" END)) battle_start_time
    ,max((CASE WHEN "$part_event"='battle_result' THEN "#event_time" END)) battle_end_time
    ,max((CASE WHEN "$part_event"='battle_result' THEN "battle_result" END)) battle_result
    ,max((CASE WHEN "$part_event"='battle_result' THEN round(cast("battle_time" AS double),1) END)) battle_time_s
    
    FROM ta.v_event_44 
    WHERE "$part_event" in ('battle_star','battle_result') 
    AND ${PartDate:date1} AND "battle_type" in (20) AND "map_id">1 ------------------ 排除掉滚服玩家缓存战力数据

    GROUP BY  "#account_id","$part_date","map_id","battle_uid"
) t_2 -------------- 战斗开始&结束

ON t_1."#account_id"=t_2."#account_id"
AND t_1.active_days=date_diff('day',date(t_1.create_role_time),date(t_2."$part_date"))

WHERE active_days${Number:number6} 
AND active_days>=0
AND "region_id"${Number:number8} 
)
GROUP BY "#account_id","region_id",date(create_role_time),cumulative_payment_R,active_days

)

GROUP BY  cumulative_payment_R,active_days