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
SELECT "#account_id","$part_event","$part_date","#event_time","change_reason","product_id","product_name","product_type",payment
,row_number() over(partition by "#account_id" ORDER BY "#event_time") paixu
,row_number() over(partition by "#account_id" ORDER BY "#event_time" DESC) paixu_desc

FROM ta.v_event_51 WHERE ${PartDate:date1} AND "$part_date" >= '2026-11-16' AND domain='release'  
AND "$part_event"  IN ('pay_log') AND payment_method='现金购买' AND payment>0
) a
LEFT JOIN 
(
    SELECT 
    "#account_id","nick_name","region_id","season"
    ,"nb_open_id","open_id","ad_platform"
    ,"create_role_time" create_role_time
    ,min("create_role_time") over(partition by "nb_open_id") openid_create_role
    ,"channel_id" reg_channel
    ,FIRST_VALUE("channel_id") OVER(PARTITION BY "nb_open_id" ORDER BY "create_role_time")  active_channel
    
    FROM ta.v_user_51   WHERE "domain"='release' AND create_role_time >= timestamp '2026-11-16 00:00:00' 
) b
ON a."#account_id"=b."#account_id"
WHERE "ad_platform"${Text:text2} AND active_channel${Text:text3} 
)
WHERE days >= 0 AND days < 7 AND days${Number:number5} 
GROUP BY  date(create_role_time),"$part_date",days,"product_id","product_name","product_type" 