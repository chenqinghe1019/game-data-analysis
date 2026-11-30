SELECT a."channel_id",a."$part_date",a."node_id",a."node_name","设备数",("设备数"*1.0000/"总数" )  "转化率" 

FROM 
(
SELECT "channel_id","$part_date","node_id","node_name"
,count(DISTINCT "#distinct_id") "设备数"
FROM 
(
SELECT "channel_id","$part_date","#event_time","node_id","node_name","#distinct_id","#account_id"
FROM v_event_22 WHERE "$part_event"='active_log' AND ${PartDate:date1} 
ORDER BY "$part_date","#event_time","node_id"
)
WHERE "node_id">=30
GROUP BY "channel_id","$part_date","node_id","node_name"
) a
LEFT JOIN 
(
SELECT "channel_id","$part_date","node_id","node_name"
,count(DISTINCT "#distinct_id") "总数"
FROM 
(
SELECT "channel_id","$part_date","#event_time","node_id","node_name","#distinct_id","#account_id"
FROM v_event_22 WHERE "$part_event"='active_log' AND ${PartDate:date1} 
ORDER BY "$part_date","#event_time","node_id"
)
WHERE "node_id"=30
GROUP BY "channel_id","$part_date","node_id","node_name"
) b
ON a."channel_id"=b."channel_id" AND a."$part_date"=b."$part_date"
ORDER BY a. "channel_id",a."$part_date" ,a."node_id"