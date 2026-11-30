SELECT date(create_role_time) create_time,"$part_date",days,"product_id","product_name","product_type"
,count(DISTINCT "#account_id") "角色数"
,count(1) "次数"
,sum(payment) "付费金额"


FROM 
(
SELECT a."#account_id","nick_name","region_id",create_role_time,reg_channel,"nb_open_id","open_id","ad_platform",openid_create_role,active_channel
,"$part_event","$part_date","#event_time",date_diff('day',date(create_role_time),date("$part_date")) days
,"change_reason","product_id","product_name","product_type",payment,paixu

FROM 
(
SELECT "#account_id","$part_event","$part_date","#event_time","change_reason","product_id","product_name","product_type",("payment"/100) payment
,row_number() over(partition by "#account_id" ORDER BY "#event_time") paixu
,row_number() over(partition by "#account_id" ORDER BY "#event_time" DESC) paixu_desc

FROM ta.v_event_44 WHERE ${PartDate:date1}  
AND "$part_event"  IN ('pay_log') 
) a
LEFT JOIN 
(
    SELECT 
    "#account_id","nick_name","region_id"
    ,"nb_open_id","open_id","ad_platform"
    ,from_unixtime("create_role_time") create_role_time
    ,min(from_unixtime("create_role_time")) over(partition by "nb_open_id") openid_create_role
    ,"channel_id" reg_channel
    ,FIRST_VALUE("channel_id") OVER(PARTITION BY "nb_open_id" ORDER BY from_unixtime("create_role_time"))  active_channel
    ,"#active_time","#reg_time","latest_online_time"
    FROM ta.v_user_44   WHERE  "domain"='release' 
) b
ON a."#account_id"=b."#account_id"
WHERE "ad_platform"${Text:text2} AND active_channel${Number:number3} 
)
WHERE days${Number:number5} 
GROUP BY  date(create_role_time),"$part_date",days,"product_id","product_name","product_type" 