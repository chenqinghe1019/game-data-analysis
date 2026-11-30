SELECT "$part_date","location_id","location_name","change_reason"

,count(DISTINCT "#account_id") "角色数",count(1) "次数",(count(1)*1.00/count(DISTINCT "#account_id")) "人均次数"

FROM 
(
SELECT "#account_id","nb_open_id","channel_id","region_id",
"$part_event","#event_time","$part_date",
"location_id","location_name","change_reason"
FROM v_event_41 WHERE "$part_event"='ad_log' AND ${PartDate:date1} AND  date_format("#event_time", '%Y-%m-%d %T:%M')>='2025-10-16 09:45'  ----- 限制事件时间
)
GROUP BY "$part_date","location_id","location_name","change_reason"