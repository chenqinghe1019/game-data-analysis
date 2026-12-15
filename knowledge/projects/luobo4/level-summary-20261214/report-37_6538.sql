-- 37_6538 每日最后关卡驻留与回流
WITH first_reg AS (
 SELECT "#user_id",min("$part_date") AS reg_day FROM ta.v_event_37
 WHERE "$part_event"='register' AND "#user_id" IS NOT NULL GROUP BY 1
), reg AS (
 SELECT "#user_id",reg_day FROM (SELECT *,reg_day AS "$part_date" FROM first_reg) t WHERE ${PartDate:date2}
), media_dim AS (
 SELECT "#user_id",max(ad_platform) ad_platform FROM ta.v_user_37 GROUP BY 1
), user_dim AS (
 SELECT r."#user_id",r.reg_day,coalesce(u.ad_platform,'自然量') media_name
 FROM reg r LEFT JOIN media_dim u ON r."#user_id"=u."#user_id"
), level_detail AS (
 SELECT e."$part_date" AS day,e."#user_id",cast(e."#event_time" AS timestamp) event_time,
 cast(e.level_id AS varchar) level_name,
 try_cast(split_part(cast(e.level_id AS varchar),'.',1) AS integer) level_major,
 coalesce(try_cast(split_part(cast(e.level_id AS varchar),'.',2) AS integer),0) level_minor,
 e."$part_event" event_name,e.is_win,d.reg_day,d.media_name,date_diff('day',date(d.reg_day),date(e."$part_date"))+1 new_day
 FROM ta.v_event_37 e JOIN user_dim d ON e."#user_id"=d."#user_id"
 WHERE e."$part_event" IN ('level_start','level_dead','level_revival','level_result')
 AND ${PartDate:date1} AND e."$part_date">=d.reg_day AND e."$part_date"<cast(current_date AS varchar)
), filtered AS (
 SELECT * FROM level_detail WHERE ${Selector:selector3} AND ${Selector:selector4}
), next_day_online AS (
 SELECT DISTINCT "$part_date" prev_day,"#user_id" FROM (
 SELECT cast(date_add('day',-1,date(e."$part_date")) AS varchar) "$part_date",e."#user_id"
 FROM ta.v_event_37 e JOIN user_dim d ON e."#user_id"=d."#user_id"
 WHERE e."$part_event"='ta_mg_show' AND e."#user_id" IS NOT NULL
 ) s WHERE ${PartDate:date1}
), per_level AS (
 SELECT day, "#user_id", new_day AS period_id, level_name, level_major, level_minor,
 max(event_time) AS last_at, count_if(event_name='level_dead') AS deaths,
 count_if(event_name='level_result' AND is_win) AS wins,
 count_if(event_name='level_start') AS attempts
 FROM filtered WHERE level_name IS NOT NULL GROUP BY 1,2,3,4,5,6
), ranked AS (
 SELECT *, row_number() OVER(PARTITION BY day,"#user_id" ORDER BY last_at DESC,level_major DESC,level_minor DESC,level_name DESC) AS rn FROM per_level
), observations AS (
 SELECT r.*, rn=1 AS stayed, date(r.day)<date_add('day',-1,current_date) AS mature,
 n."#user_id" IS NOT NULL AS returned
 FROM ranked r LEFT JOIN next_day_online n ON rn=1 AND r.day=n.prev_day AND r."#user_id"=n."#user_id"
 WHERE NOT(level_major=0 AND level_minor=0)
), player_level AS (
 SELECT period_id,level_name,level_major,level_minor,"#user_id",
 IF(sum(wins)>0,-1,sum(greatest(attempts,1))) bucket,sum(deaths) deaths_n,
 bool_or(stayed) stayed,bool_or(stayed AND mature) eligible,bool_or(stayed AND mature AND returned) back_flag
 FROM observations GROUP BY level_name,level_major,level_minor,"#user_id",ROLLUP(period_id)
), stats AS (
 SELECT period_id,level_name,level_major,level_minor,coalesce(bucket,-2) band_id,
 count(*) entrants,count_if(bucket=-1) passed,count_if(bucket>0) failed,
 sum(deaths_n) deaths_n,count_if(deaths_n>0) dead_n,count_if(stayed) stay_n,
 count_if(eligible) eligible,count_if(back_flag) back_n
 FROM player_level GROUP BY period_id,level_name,level_major,level_minor,ROLLUP(bucket)
)
SELECT coalesce(concat('D',cast(period_id as varchar)),'汇总') AS "新增天数",concat('关卡',level_name) AS "关卡名称",
 CASE band_id WHEN -2 THEN '合计' WHEN -1 THEN '已通过' ELSE '未通关' END AS "通关状态",
 IF(band_id>0,concat('第',cast(band_id as varchar),'次失败'),'—') AS "第几次失败",
 entrants AS "进入人数",passed AS "已通关人数",failed AS "未通关人数",stay_n AS "驻留人数",
 cast(1.0000*deaths_n/nullif(dead_n,0) as decimal(18,2)) AS "人均死亡次数",
 IF(eligible>0,back_n) AS "驻留次日回流人数",
 cast(1.0000*back_n/nullif(eligible,0) as decimal(18,4)) AS "驻留次日回流率",
 cast(1.0000*(eligible-back_n)/nullif(eligible,0) as decimal(18,4)) AS "驻留流失率"
FROM stats ORDER BY period_id NULLS FIRST,level_major,level_minor,level_name,band_id
