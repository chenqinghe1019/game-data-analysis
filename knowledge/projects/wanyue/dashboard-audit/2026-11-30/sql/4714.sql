SELECT 
"新增日期",
"ad_platform" "媒体平台",
sum(if(login_days<=1,"分母",0)) "新增首日付费",
CAST(if(sum(if(login_days<=2,"分母",0))=0,0,sum(if(login_days=2,"分子",0))*1.00*100/sum(if(login_days<=2,"分母",0))  ) AS varchar) ||'%' "2留",
CAST(if(sum(if(login_days<=3,"分母",0))=0,0,sum(if(login_days=3,"分子",0))*1.00*100/sum(if(login_days<=3,"分母",0))  ) AS varchar) ||'%' "3留",
CAST(if(sum(if(login_days<=4,"分母",0))=0,0,sum(if(login_days=4,"分子",0))*1.00*100/sum(if(login_days<=4,"分母",0))  ) AS varchar) ||'%' "4留",
CAST(if(sum(if(login_days<=5,"分母",0))=0,0,sum(if(login_days=5,"分子",0))*1.00*100/sum(if(login_days<=5,"分母",0))  ) AS varchar) ||'%' "5留",
CAST(if(sum(if(login_days<=6,"分母",0))=0,0,sum(if(login_days=6,"分子",0))*1.00*100/sum(if(login_days<=6,"分母",0))  ) AS varchar) ||'%' "6留",
CAST(if(sum(if(login_days<=7,"分母",0))=0,0,sum(if(login_days=7,"分子",0))*1.00*100/sum(if(login_days<=7,"分母",0))  ) AS varchar) ||'%' "7留",
CAST(if(sum(if(login_days<=8,"分母",0))=0,0,sum(if(login_days=8,"分子",0))*1.00*100/sum(if(login_days<=8,"分母",0))  ) AS varchar) ||'%' "8留",
CAST(if(sum(if(login_days<=9,"分母",0))=0,0,sum(if(login_days=9,"分子",0))*1.00*100/sum(if(login_days<=9,"分母",0))  ) AS varchar) ||'%' "9留",
CAST(if(sum(if(login_days<=10,"分母",0))=0,0,sum(if(login_days=10,"分子",0))*1.00*100/sum(if(login_days<=10,"分母",0))  ) AS varchar) ||'%' "10留",
CAST(if(sum(if(login_days<=11,"分母",0))=0,0,sum(if(login_days=11,"分子",0))*1.00*100/sum(if(login_days<=11,"分母",0))  ) AS varchar) ||'%' "11留",
CAST(if(sum(if(login_days<=12,"分母",0))=0,0,sum(if(login_days=12,"分子",0))*1.00*100/sum(if(login_days<=12,"分母",0))  ) AS varchar) ||'%' "12留",
CAST(if(sum(if(login_days<=13,"分母",0))=0,0,sum(if(login_days=13,"分子",0))*1.00*100/sum(if(login_days<=13,"分母",0))  ) AS varchar) ||'%' "13留",
CAST(if(sum(if(login_days<=14,"分母",0))=0,0,sum(if(login_days=14,"分子",0))*1.00*100/sum(if(login_days<=14,"分母",0))  ) AS varchar) ||'%' "14留",
CAST(if(sum(if(login_days<=21,"分母",0))=0,0,sum(if(login_days=21,"分子",0))*1.00*100/sum(if(login_days<=21,"分母",0))  ) AS varchar) ||'%' "21留",
CAST(if(sum(if(login_days<=30,"分母",0))=0,0,sum(if(login_days=30,"分子",0))*1.00*100/sum(if(login_days<=30,"分母",0))  ) AS varchar) ||'%' "30留",
CAST(if(sum(if(login_days<=45,"分母",0))=0,0,sum(if(login_days=45,"分子",0))*1.00*100/sum(if(login_days<=45,"分母",0))  ) AS varchar) ||'%' "45留",
CAST(if(sum(if(login_days<=60,"分母",0))=0,0,sum(if(login_days=60,"分子",0))*1.00*100/sum(if(login_days<=60,"分母",0))  ) AS varchar) ||'%' "60留",
CAST(if(sum(if(login_days<=75,"分母",0))=0,0,sum(if(login_days=75,"分子",0))*1.00*100/sum(if(login_days<=75,"分母",0))  ) AS varchar) ||'%' "75留",
CAST(if(sum(if(login_days<=90,"分母",0))=0,0,sum(if(login_days=90,"分子",0))*1.00*100/sum(if(login_days<=90,"分母",0))  ) AS varchar) ||'%' "90留",
CAST(if(sum(if(login_days<=105,"分母",0))=0,0,sum(if(login_days=105,"分子",0))*1.00*100/sum(if(login_days<=105,"分母",0))  ) AS varchar) ||'%' "105留",
CAST(if(sum(if(login_days<=120,"分母",0))=0,0,sum(if(login_days=120,"分子",0))*1.00*100/sum(if(login_days<=120,"分母",0))  ) AS varchar) ||'%' "120留",
CAST(if(sum(if(login_days<=135,"分母",0))=0,0,sum(if(login_days=135,"分子",0))*1.00*100/sum(if(login_days<=135,"分母",0))  ) AS varchar) ||'%' "135留",
CAST(if(sum(if(login_days<=150,"分母",0))=0,0,sum(if(login_days=150,"分子",0))*1.00*100/sum(if(login_days<=150,"分母",0))  ) AS varchar) ||'%' "150留",
CAST(if(sum(if(login_days<=180,"分母",0))=0,0,sum(if(login_days=180,"分子",0))*1.00*100/sum(if(login_days<=180,"分母",0))  ) AS varchar) ||'%' "180留",
CAST(if(sum(if(login_days<=210,"分母",0))=0,0,sum(if(login_days=180,"分子",0))*1.00*100/sum(if(login_days<=180,"分母",0))  ) AS varchar) ||'%' "210留",
CAST(if(sum(if(login_days<=240,"分母",0))=0,0,sum(if(login_days=180,"分子",0))*1.00*100/sum(if(login_days<=180,"分母",0))  ) AS varchar) ||'%' "240留",
CAST(if(sum(if(login_days<=270,"分母",0))=0,0,sum(if(login_days=180,"分子",0))*1.00*100/sum(if(login_days<=180,"分母",0))  ) AS varchar) ||'%' "270留",
CAST(if(sum(if(login_days<=300,"分母",0))=0,0,sum(if(login_days=180,"分子",0))*1.00*100/sum(if(login_days<=180,"分母",0))  ) AS varchar) ||'%' "300留",
CAST(if(sum(if(login_days<=330,"分母",0))=0,0,sum(if(login_days=180,"分子",0))*1.00*100/sum(if(login_days<=180,"分母",0))  ) AS varchar) ||'%' "330留",
CAST(if(sum(if(login_days<=360,"分母",0))=0,0,sum(if(login_days=180,"分子",0))*1.00*100/sum(if(login_days<=180,"分母",0))  ) AS varchar) ||'%' "360留"


FROM 
(
SELECT date(openid_create_role) "新增日期","ad_platform",login_days,first_pay_days
,count(DISTINCT if(first_pay_days=login_days,"nb_open_id",NULL)) "分母"
,count(DISTINCT if(first_pay_days<=login_days,"nb_open_id",NULL)) "分子"
FROM 
(

SELECT "ad_platform",c."#account_id","nb_open_id",openid_create_role,active_channel,"system",min(paytime) over(partition by "nb_open_id") first_paytime,date(logintime) logindate
,date_diff('day',date(openid_create_role),date(min(paytime) over(partition by "nb_open_id")))+1 first_pay_days
,date_diff('day',date(openid_create_role),date(logintime))+1 login_days

FROM 
(
    SELECT a."#account_id","system",paytime,logintime,count(1)
    FROM 
    (
    SELECT "channel_id" pay_channel_id,"system","#account_id",date("#event_time") paytime
    FROM ta.v_event_44 WHERE "$part_event"='pay_log' AND ${PartDate:date6} AND "payment">0 
    ) a
    LEFT JOIN 
    (
    SELECT "channel_id" login_channel_id,"#account_id",date("#event_time") logintime
    FROM ta.v_event_44 WHERE "$part_event" in ('ta_mg_show','active_log','in_out_log') AND ${PartDate:date6}  
    ) b
    ON a."#account_id"=b."#account_id" 
    GROUP BY a."#account_id","system",paytime,logintime
) c
LEFT JOIN 
(
    SELECT "#account_id","nick_name","region_id","open_id","nb_open_id",
    from_unixtime("create_role_time") create_time,
    min(from_unixtime("create_role_time")) over(partition by "nb_open_id") openid_create_role,
    "channel_id" reg_channel,
    FIRST_VALUE("channel_id") OVER(PARTITION BY "nb_open_id" ORDER BY from_unixtime("create_role_time"))  active_channel,
    "latest_online_time",
     "ad_platform","domain"
    FROM ta.v_user_44  WHERE  "domain"='release'
) d
ON c."#account_id"=d."#account_id"
)
WHERE date_format(openid_create_role, '%Y-%m-%d %T:%M')>='2025-12-19 11:53'  ----- 限制事件时间   
AND date(openid_create_role)${Time:time2} 
AND "ad_platform"${Text:text4}
AND active_channel${Number:number4} 

GROUP BY date(openid_create_role),"ad_platform",login_days,first_pay_days
ORDER BY  date(openid_create_role),"ad_platform",login_days,first_pay_days
)

group BY "新增日期"  ,"ad_platform"
ORDER BY "新增日期" DESC,"ad_platform"