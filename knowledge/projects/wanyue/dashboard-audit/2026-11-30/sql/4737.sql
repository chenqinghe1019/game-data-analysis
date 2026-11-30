SELECT date("#event_time") "日期",hour("#event_time") hour,minute("#event_time") minute,sum("online_count") "在线人数" 
FROM v_event_44 WHERE "$part_event"='online_log' AND  ${PartDate:date1}
GROUP BY date("#event_time"),hour("#event_time"),minute("#event_time")
ORDER BY date("#event_time") DESC ,hour("#event_time") DESC ,minute("#event_time")DESC 