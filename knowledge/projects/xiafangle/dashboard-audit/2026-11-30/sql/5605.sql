
select      row_number() over(
                order by d."$part_date" desc,
                         try_cast(d."region_id" as bigint) desc,
                         d."region_id" desc
            ) "序号",
            d."$part_date",
            cast(cast(d."region_id" as double) as bigint) "区服ID",
            date(e."server_open_time") "开服时间",
            d."DAU",
            d."完成每日任务6个+",
            d."完成每日任务8个+",
            d."历史累充超过3k",
            d."历史累充超过5k",
            d."历史累充超过1W",
            d."历史累充超过2W",
            d."历史累充超过3W",
            d."1.1之后累充超过3k",
            d."1.1之后累充超过5k",
            d."1.1之后累充超过1W"
from
(
    select      c."$part_date",
                c."region_id",
                count(distinct c."#account_id") "DAU",
                count(distinct
                    if(
                        coalesce(c."完成每日任务数量",0) between 1 and 5,
                        c."#account_id",
                        null
                    )
                ) "完成每日任务1~5个",
                count(distinct
                    if(
                        coalesce(c."完成每日任务数量",0) >= 6,
                        c."#account_id",
                        null
                    )
                ) "完成每日任务6个+",
                count(distinct
                    if(
                        coalesce(c."完成每日任务数量",0) >= 8,
                        c."#account_id",
                        null
                    )
                ) "完成每日任务8个+",
                count(distinct if(coalesce(p.total_payment,0) >= 3000,c."#account_id",null)) "历史累充超过3k",
                count(distinct if(coalesce(p.total_payment,0) >= 5000,c."#account_id",null)) "历史累充超过5k",
                count(distinct if(coalesce(p.total_payment,0) >= 10000,c."#account_id",null)) "历史累充超过1W",
                count(distinct if(coalesce(p.total_payment,0) >= 20000,c."#account_id",null)) "历史累充超过2W",
                count(distinct if(coalesce(p.total_payment,0) >= 30000,c."#account_id",null)) "历史累充超过3W",
                count(distinct if(coalesce(p.total_payment_1_1,0) >= 3000,c."#account_id",null)) "1.1之后累充超过3k",
                count(distinct if(coalesce(p.total_payment_1_1,0) >= 5000,c."#account_id",null)) "1.1之后累充超过5k",
                count(distinct if(coalesce(p.total_payment_1_1,0) >= 10000,c."#account_id",null)) "1.1之后累充超过1W"
    from
    (
        select      a."$part_date",
                    a."region_id",
                    a."#account_id",
                    b."完成每日任务数量"
        from
        (
            select      "$part_date",
                        cast("region_id" as varchar) "region_id",
                        cast("#account_id" as varchar) "#account_id"
            from        ta.v_event_41
            where       "$part_event" = 'in_out_log'
                        and "domain" = 'release'
                        and ${PartDate:date1}
                        and "#account_id" is not null
                        -- 区服筛选：必须加在DAU主表
                        and try_cast("region_id" as double) ${Number:number}
            group by    1,2,3
        )a
        left join
        (
            select      "$part_date",
                        cast("#account_id" as varchar) "#account_id",
                        count(distinct "task_id") "完成每日任务数量"
            from        ta.v_event_41
            where       "$part_event" = 'mission_finish_log'
                        and "domain" = 'release'
                        and ${PartDate:date1}
                        and try_cast("task_type" as integer) = 1
                        and "#account_id" is not null
            group by    1,2
        )b
            on a."$part_date" = b."$part_date"
            and a."#account_id" = b."#account_id"
    )c
    left join
    (
        select      cast("#account_id" as varchar) "#account_id",
                    sum(try_cast("payment" as double) / 100.0000) total_payment,
                    sum(
                        if(
                            "$part_date" >= '2026-01-01',
                            try_cast("payment" as double) / 100.0000,
                            0
                        )
                    ) total_payment_1_1
        from        ta.v_event_41
        where       "$part_event" = 'pay_log'
                    and "domain" = 'release'
                    and "$part_date" <= cast(date(now()) as varchar)
                    and try_cast("payment" as double) > 0
                    and coalesce(try_cast("pay_result" as double),1) = 1
                    and "#account_id" is not null
        group by    1
    )p
        on c."#account_id" = p."#account_id"
    group by    1,2
)d
left join
(
    select      s."region_id",
                s."server_open_time"
    from
    (
        select      cast("region_id" as varchar) "region_id",
                    "server_open_time",
                    count(1) players,
                    row_number() over(
                        partition by cast("region_id" as varchar)
                        order by count(1) desc,"server_open_time"
                    ) paixu
        from        ta.v_user_41
        where       "domain" = 'release'
                    and "region_id" is not null
                    and try_cast("region_id" as double) ${Number:number}
                    and "server_open_time" is not null
        group by    1,2
    )s
    where       s.paixu = 1
)e
    on d."region_id" = e."region_id"
order by    "序号"
