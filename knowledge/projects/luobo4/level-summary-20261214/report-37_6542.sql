-- 【区间汇总】萝卜4小游戏-关卡付费项目
WITH reg AS (
 SELECT "#user_id",min("$part_date") reg_day FROM ta.v_event_37
 WHERE "$part_event"='register' AND ${PartDate:date2} GROUP BY 1
), users_dim AS (
 SELECT r.*,coalesce(u.ad_platform,'自然量') media_name
 FROM reg r LEFT JOIN ta.v_user_37 u ON r."#user_id"=u."#user_id"
), raw_orders AS (
 SELECT e."#user_id",e."$part_date" AS day,d.reg_day,d.media_name,
 cast(e."#event_time" AS timestamp) pay_time,try_cast(e.pay_amount AS decimal(18,2)) amount,
 coalesce(nullif(trim(cast(e.product_name AS varchar)),''),cast(e.product_id AS varchar),'未知商品') item,
 coalesce(nullif(trim(cast(e.order_id AS varchar)),''),concat('__missing__|',cast(e."#event_time" AS varchar),'|',coalesce(cast(e.product_id AS varchar),''),'|',cast(e.pay_amount AS varchar))) oid
 FROM ta.v_event_37 e JOIN users_dim d ON e."#user_id"=d."#user_id"
 WHERE e."$part_event"='order_finish' AND ${PartDate:date1}
 AND e."#event_time" IS NOT NULL AND try_cast(e.pay_amount AS double)>0
), orders_ok AS (
 SELECT * FROM (SELECT *,row_number() over(partition by "#user_id",oid order by pay_time,amount,item) seq FROM raw_orders) o
 WHERE seq=1 AND ${Selector:selector3} AND ${Selector:selector4}
), history_levels AS (
 SELECT e."#user_id",cast(e."#event_time" AS timestamp) ts,cast(e.level_id AS varchar) lvl
 FROM ta.v_event_37 e JOIN (SELECT DISTINCT "#user_id" FROM orders_ok) p ON e."#user_id"=p."#user_id"
 WHERE e."$part_event" IN ('level_start','level_dead','level_revival','level_result')
 AND e.level_id IS NOT NULL AND e."#event_time" IS NOT NULL
), assigned AS (
 SELECT o."#user_id",o.oid,o.item,o.amount,
 max_by(h.lvl,row(h.ts,try_cast(split_part(h.lvl,'.',1) AS integer),coalesce(try_cast(split_part(h.lvl,'.',2) AS integer),0),h.lvl)) lvl
 FROM orders_ok o JOIN history_levels h ON o."#user_id"=h."#user_id" AND h.ts<=o.pay_time
 GROUP BY 1,2,3,4
)
SELECT concat('关卡',lvl) AS "关卡名称",item AS "付费项目",
 count(distinct "#user_id") AS "付费人数",sum(amount) AS "付费金额（元）"
FROM assigned WHERE lvl NOT IN ('0','0.0')
GROUP BY lvl,item
ORDER BY try_cast(split_part(lvl,'.',1) AS integer),coalesce(try_cast(split_part(lvl,'.',2) AS integer),0),lvl,4 DESC,item
