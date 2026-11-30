SELECT   
    year(t.pay_date) AS "年份",  
    month(t.pay_date) AS "月份",  
    t.pay_date AS "日期",  
    t.active_channel,  
    t.event_channel,
    coalesce(c.channel_name, '未获取') AS "event_channel名称",
  
    round(  
        sum(  
            if(lower(t."system") = 'ios', t.payment, 0)  
        ),  
        2  
    ) AS "IOS内购流水",  
  
    round(  
        sum(  
            if(lower(t."system") <> 'ios', t.payment, 0)  
        ),  
        2  
    ) AS "安卓内购流水",  
  
    round(  
        sum(t.payment),  
        2  
    ) AS "内购流水",  
  
    round(  
        sum(  
            if(  
                t.active_channel in ('3056211' ,'3056214')
                AND t.event_channel IN ( 
                    SELECT DISTINCT  
                        cast("channel_id" AS varchar) 
                    FROM ta_ext.channel_id_41 
                    WHERE "channel_type" IN ( 
                        '官方Android渠道', 
                        '官方Apple渠道'
                    ) 
                ), 
                t.payment,  
                0  
            )  
        ),  
        2  
    ) AS "转端流水"  
  
FROM  
(  
    SELECT  
        u.active_channel,  
  
        cast(p."channel_id" AS varchar) AS event_channel,  
  
        p."system",  
  
        date(p."$part_date") AS pay_date,  
  
        cast(p."payment" AS double) / 100.0 AS payment  
  
    FROM ta.v_event_41 p  
  
    INNER JOIN  
    (  
        SELECT  
            "nb_open_id",  
  
            min_by(  
                cast("channel_id" AS varchar),  
                "create_role_time"  
            ) AS active_channel  
  
        FROM ta.v_user_41  
  
        WHERE "domain" = 'release'  
          AND "nb_open_id" IS NOT NULL  
          AND "channel_id" IS NOT NULL  
          AND "create_role_time" IS NOT NULL  
  
        GROUP BY  
            "nb_open_id"  
    ) u  
        ON p."nb_open_id" = u."nb_open_id"  
  
    WHERE p."$part_event" = 'pay_log'  
      AND p."domain" = 'release'  
      AND p."nb_open_id" IS NOT NULL  
      AND p."channel_id" IS NOT NULL  
      AND p."payment" > 0  
      AND p.${PartDate:date1} 
) t  

LEFT JOIN
(
    SELECT
        cast("channel_id" AS varchar) AS channel_id,
        max(cast("channel_name" AS varchar)) AS channel_name
    FROM ta_ext.channel_id_41
    WHERE "channel_id" IS NOT NULL
    GROUP BY
        cast("channel_id" AS varchar)
) c
    ON t.event_channel = c.channel_id
  
GROUP BY  
    year(t.pay_date),  
    month(t.pay_date),  
    t.pay_date,  
    t.active_channel,  
    t.event_channel,
    c.channel_name
  
ORDER BY  
    t.pay_date,  
    t.active_channel,  
    t.event_channel