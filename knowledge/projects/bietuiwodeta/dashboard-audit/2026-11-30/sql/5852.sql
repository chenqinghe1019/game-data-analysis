SELECT "新增时间","版本","激活渠道","媒体平台","node_id","node_name","账号数"
,ROUND("账号数"*1.0000/NULLIF(MAX(IF("node_id"=1,"账号数",NULL)) OVER(PARTITION BY "新增时间","版本","激活渠道","媒体平台"),0),4) "漏斗百分比"
FROM
(
SELECT DATE(openid_create_role) "新增时间"
,        CASE             when openid_create_role >TIMESTAMP '2026-11-19 19:37:20' then '进游流程v3（回退v1）'             WHEN openid_create_role >                  TIMESTAMP '2026-11-19 13:18:00'             THEN '进游流程v2'             ELSE '进游流程v1'         END "版本"
,active_channel "激活渠道"
,"ad_platform" "媒体平台"
,"node_id"
,"node_name"
,COUNT(DISTINCT "nb_open_id") "账号数"
FROM
(
SELECT "#account_id","nick_name","region_id","nb_open_id","open_id","domain"
,"channel_id" reg_channel,"total_pay_amount","create_role_time"
,MIN("create_role_time") OVER(PARTITION BY "nb_open_id") openid_create_role
,FROM_UNIXTIME("latest_online_time") latest_online_time
,"channel_id"
,FIRST_VALUE("channel_id") OVER(PARTITION BY "nb_open_id" ORDER BY "create_role_time") active_channel
,IF("ad_platform" IS NULL,'自然量',"ad_platform") "ad_platform"
FROM ta.v_user_51
) t_1
LEFT JOIN
(
SELECT "#account_id","$part_date","#event_time","$part_event"
,CASE
WHEN "$part_event" IN ('ta_app_start','ta_app_end','active_log','create_role','Login','in_out_log') THEN 1
WHEN "$part_event"='battle_start'  AND "map_id"=10001 THEN 2
WHEN "$part_event"='battle_result' AND "map_id"=10001 THEN 3
WHEN "$part_event"='battle_start'  AND "map_id"=10002 THEN 4
WHEN "$part_event"='battle_result' AND "map_id"=10002 THEN 5
WHEN "$part_event"='battle_start'  AND "map_id"=10003 THEN 6
WHEN "$part_event"='battle_result' AND "map_id"=10003 THEN 7
WHEN "$part_event"='battle_start'  AND "map_id"=10004 THEN 8
WHEN "$part_event"='battle_result' AND "map_id"=10004 THEN 9
WHEN "$part_event"='battle_start'  AND "map_id"=10005 THEN 10
WHEN "$part_event"='battle_result' AND "map_id"=10005 THEN 11
WHEN "$part_event"='battle_start'  AND "map_id"=10006 THEN 12
WHEN "$part_event"='battle_result' AND "map_id"=10006 THEN 13
WHEN "$part_event"='battle_start'  AND "map_id"=10007 THEN 14
WHEN "$part_event"='battle_result' AND "map_id"=10007 THEN 15
WHEN "$part_event"='battle_start'  AND "map_id"=10008 THEN 16
WHEN "$part_event"='battle_result' AND "map_id"=10008 THEN 17
WHEN "$part_event"='battle_start'  AND "map_id"=10009 THEN 18
WHEN "$part_event"='battle_result' AND "map_id"=10009 THEN 19
WHEN "$part_event"='pay_log' AND "payment_method"='现金购买' THEN 20
END "node_id"
,CASE
WHEN "$part_event" IN ('ta_app_start','ta_app_end','active_log','create_role','Login','in_out_log') THEN '新增'
WHEN "$part_event"='battle_start' AND "map_id"=10001 THEN '1-1战斗开始'
WHEN "$part_event"='battle_result' AND "map_id"=10001 THEN '1-1战斗结算'
WHEN "$part_event"='battle_start' AND "map_id"=10002 THEN '1-2战斗开始'
WHEN "$part_event"='battle_result' AND "map_id"=10002 THEN '1-2战斗结算'
WHEN "$part_event"='battle_start' AND "map_id"=10003 THEN '1-3战斗开始'
WHEN "$part_event"='battle_result' AND "map_id"=10003 THEN '1-3战斗结算'
WHEN "$part_event"='battle_start' AND "map_id"=10004 THEN '2-1战斗开始'
WHEN "$part_event"='battle_result' AND "map_id"=10004 THEN '2-1战斗结算'
WHEN "$part_event"='battle_start' AND "map_id"=10005 THEN '2-2战斗开始'
WHEN "$part_event"='battle_result' AND "map_id"=10005 THEN '2-2战斗结算'
WHEN "$part_event"='battle_start' AND "map_id"=10006 THEN '2-3战斗开始'
WHEN "$part_event"='battle_result' AND "map_id"=10006 THEN '2-3战斗结算'
WHEN "$part_event"='battle_start' AND "map_id"=10007 THEN '3-1战斗开始'
WHEN "$part_event"='battle_result' AND "map_id"=10007 THEN '3-1战斗结算'
WHEN "$part_event"='battle_start' AND "map_id"=10008 THEN '3-2战斗开始'
WHEN "$part_event"='battle_result' AND "map_id"=10008 THEN '3-2战斗结算'
WHEN "$part_event"='battle_start' AND "map_id"=10009 THEN '3-3战斗开始'
WHEN "$part_event"='battle_result' AND "map_id"=10009 THEN '3-3战斗结算'
WHEN "$part_event"='pay_log' AND "payment">0 THEN '首日付费'
END "node_name"
FROM ta.v_event_51
WHERE "$part_event" IN ('ta_app_start','ta_app_end','active_log','create_role','Login','in_out_log','pay_log','battle_start','battle_result')
AND ${PartDate:date1}
AND CASE WHEN "$part_event" IN ('battle_start','battle_result') THEN "map_id" IN (10001,10002,10003,10004,10005,10006,10007,10008,10009) ELSE "map_id" IS NULL END
) t_2
ON t_1."#account_id"=t_2."#account_id"
WHERE DATE(openid_create_role)=DATE("$part_date")
AND active_channel NOT IN ('0','10000')

GROUP BY DATE(openid_create_role),        CASE             when openid_create_role >TIMESTAMP '2026-11-19 19:37:20' then '进游流程v3（回退v1）'             WHEN openid_create_role >                  TIMESTAMP '2026-11-19 13:18:00'             THEN '进游流程v2'             ELSE '进游流程v1'         END,active_channel,"ad_platform","node_id","node_name"
) result
ORDER BY "新增时间" DESC,"版本","激活渠道","媒体平台","node_id","node_name"