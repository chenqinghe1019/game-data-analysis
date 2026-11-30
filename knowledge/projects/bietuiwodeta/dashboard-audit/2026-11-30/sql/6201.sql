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
SELECT 
c."#account_id","nb_open_id",openid_create_role,active_channel,"ad_platform"
,"system",min(paytime) over(partition by "nb_open_id")first_paytime,date(logintime) logindate
,date_diff('day',date(openid_create_role),date(min(paytime) over(partition by "nb_open_id")))+1 first_pay_days
,date_diff('day',date(openid_create_role),date(logintime))+1 login_days

FROM 
(
SELECT a."#account_id","system",paytime,logintime,count(1)
FROM 
(
SELECT "#account_id","$part_date" logintime,count(1) logintimes
FROM ta.v_event_51 WHERE "$part_event" in ('active_log','create_role','Login','in_out_log') 
AND ${PartDate:date1}
GROUP BY "#account_id","$part_date"
) a
LEFT JOIN 
(
SELECT "system","#account_id","$part_event","$part_date" paytime,"payment_method",round(sum("payment"),2) payment
FROM ta.v_event_51 WHERE "$part_event" in ('pay_log') AND "payment_method"='现金购买'
AND ${PartDate:date1}
GROUP BY "system","#account_id","$part_event","$part_date","payment_method"
) b
ON a."#account_id"=b."#account_id" 
GROUP BY a."#account_id","system",paytime,logintime
) c
LEFT JOIN 
(
SELECT "#account_id","nick_name","region_id","nb_open_id","open_id","domain","channel_id","total_pay_amount"
,"create_role_time",min(("create_role_time")) over(partition by "nb_open_id") openid_create_role
,from_unixtime("latest_online_time") latest_online_time
,"channel_id",FIRST_VALUE("channel_id") OVER(PARTITION BY "nb_open_id" ORDER BY ("create_role_time")) active_channel
,if("ad_platform" IS NULL,'自然量',"ad_platform") "ad_platform"
FROM ta.v_user_51 
) d
ON c."#account_id"=d."#account_id"
)

GROUP BY date(openid_create_role),"ad_platform",login_days,first_pay_days

)
WHERE date("新增日期") >=date('2026-11-16') AND date("新增日期") <=date(now()) AND "ad_platform"${Text:text2}
group BY "新增日期","ad_platform"
ORDER BY "新增日期" DESC ,"ad_platform" 