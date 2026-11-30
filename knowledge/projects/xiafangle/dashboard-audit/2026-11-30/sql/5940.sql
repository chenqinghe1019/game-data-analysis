
select
    q."日期",
    q."微端包ID",
    max(ch."微端包名称") as "微端包名称",
    case
        when grouping(q."新增类型") = 1 then '汇总'
        else q."新增类型"
    end as "新增类型",

    sum(q."渠道新增玩家数") as "渠道新增玩家数",
    sum(q."渠道新增首日付费玩家数") as "渠道新增首日付费玩家数",
    round(sum(q."渠道新增首日充值金额"), 2) as "渠道新增首日充值金额",
    round(sum(q."渠道新增后续总付费金额"), 2) as "渠道新增后续总付费金额",

    coalesce(
        round(
            sum(q."渠道新增首日付费玩家数") * 1.0000
            / nullif(sum(q."渠道新增玩家数"), 0), 4
        ), 0
    ) as "渠道新增首日付费率",

    coalesce(
        round(
            sum(q."渠道新增首日充值金额") * 1.0000
            / nullif(sum(q."渠道新增玩家数"), 0), 2
        ), 0
    ) as "新增首日ARPU",

    coalesce(
        round(
            sum(q."渠道新增首日充值金额") * 1.0000
            / nullif(sum(q."渠道新增首日付费玩家数"), 0), 2
        ), 0
    ) as "新增首日ARPPU",

    round(sum(q."IOS内购流水"), 2) as "IOS内购流水",
    round(sum(q."安卓内购流水"), 2) as "安卓内购流水",
    round(sum(q."内购流水"), 2) as "内购流水",

    sum(q."DAU") as "DAU",
    sum(q."付费人数") as "付费人数",

    coalesce(
        round(
            sum(q."付费人数") * 1.0000
            / nullif(sum(q."DAU"), 0), 4
        ), 0
    ) as "付费率",

    coalesce(
        round(
            sum(q."内购流水") * 1.0000
            / nullif(sum(q."DAU"), 0), 2
        ), 0
    ) as "ARPU",

    coalesce(
        round(
            sum(q."内购流水") * 1.0000
            / nullif(sum(q."付费人数"), 0), 2
        ), 0
    ) as "ARPPU"

from
(
    select
        date(a."$part_date") as "日期",
        a.event_channel as "微端包ID",
        a.user_type as "新增类型",

        case
            when a.has_login = 1
             and a."$part_date" = a.first_login_date
            then 1 else 0
        end as "渠道新增玩家数",

        case
            when a.has_login = 1
             and a."$part_date" = a.first_login_date
             and a.payment > 0
            then 1 else 0
        end as "渠道新增首日付费玩家数",

        case
            when a.has_login = 1
             and a."$part_date" = a.first_login_date
            then a.payment else 0
        end as "渠道新增首日充值金额",

        case
            when a.has_login = 1
             and a."$part_date" = a.first_login_date
            then a.payment_since_first else 0
        end as "渠道新增后续总付费金额",

        a.ios_payment as "IOS内购流水",
        a.android_payment as "安卓内购流水",
        a.payment as "内购流水",
        a.has_login as "DAU",

        case
            when a.payment > 0 then 1
            else 0
        end as "付费人数"

    from
    (
        select
            t.*,

            sum(
                case
                    when t.first_login_date is not null
                     and t."$part_date" >= t.first_login_date
                    then t.payment
                    else 0
                end
            ) over (
                partition by
                    t."nb_open_id",
                    t.event_channel
            ) as payment_since_first

        from
        (
            select
                x.*,

                min(
                    case
                        when x.has_login = 1
                        then x."$part_date"
                    end
                ) over (
                    partition by
                        x."nb_open_id",
                        x.event_channel
                ) as first_login_date

            from
            (
                select
                    e."$part_date",
                    e."nb_open_id",

                    cast(e."channel_id" as varchar) as event_channel,

                    u.user_type,

                    max(
                        case
                            when e."$part_event" = 'in_out_log'
                            then 1 else 0
                        end
                    ) as has_login,

                    sum(
                        case
                            when e."$part_event" = 'pay_log'
                            then coalesce(try_cast(e."payment" as double), 0)
                            else 0
                        end
                    ) / 100.0 as payment,

                    sum(
                        case
                            when e."$part_event" = 'pay_log'
                             and e."system" = 'ios'
                            then coalesce(try_cast(e."payment" as double), 0)
                            else 0
                        end
                    ) / 100.0 as ios_payment,

                    sum(
                        case
                            when e."$part_event" = 'pay_log'
                             and (
                                 e."system" <> 'ios'
                                 or e."system" is null
                             )
                            then coalesce(try_cast(e."payment" as double), 0)
                            else 0
                        end
                    ) / 100.0 as android_payment

                from ta.v_event_41 e

                inner join
                (
                    select
                        s."nb_open_id",
                        s.ad_platform,

                        case
                            when s.active_channel in ('3056211', '3056214')
                            then '转端用户'
                            else '端包用户'
                        end as user_type

                    from
                    (
                        select
                            "nb_open_id",

                            min_by(
                                cast("channel_id" as varchar),
                                "create_role_time"
                            ) as active_channel,

                            min_by(
                                coalesce(
                                    nullif(
                                        trim(cast("ad_platform" as varchar)),
                                        ''
                                    ),
                                    'natural'
                                ),
                                "create_role_time"
                            ) as ad_platform

                        from ta.v_user_41

                        where "domain" = 'release'
                          and "nb_open_id" is not null
                          and "channel_id" is not null
                          and "create_role_time" is not null

                        group by "nb_open_id"
                    ) s

                    where s.ad_platform ${Text:text3}

                      and (
                          s.active_channel in ('3056211', '3056214')

                          or s.active_channel in (
                              select distinct
                                  cast("channel_id" as varchar)
                              from ta_ext.channel_id_41
                              where "channel_type" in (
                                  '官方Android渠道',
                                  '官方Apple渠道'
                              )
                          )
                      )
                ) u
                    on e."nb_open_id" = u."nb_open_id"

                where e."$part_date" >= '2025-10-16'
                  and e."$part_date" <= date_format(
                      current_date,
                      '%Y-%m-%d'
                  )

                  and e."$part_event" in (
                      'in_out_log',
                      'pay_log'
                  )

                  and e."domain" = 'release'
                  and e."nb_open_id" is not null
                  and e."channel_id" is not null

                  and cast(e."channel_id" as varchar) in (
                      select distinct
                          cast("channel_id" as varchar)
                      from ta_ext.channel_id_41
                      where "channel_type" in (
                          '官方Android渠道',
                          '官方Apple渠道'
                      )
                  )

                  and (
                      e."$part_event" = 'in_out_log'

                      or (
                          e."$part_event" = 'pay_log'
                          and try_cast(e."payment" as double) > 0
                      )
                  )

                group by
                    e."$part_date",
                    e."nb_open_id",
                    cast(e."channel_id" as varchar),
                    u.user_type
            ) x
        ) t
    ) a

    where ${PartDate:date}

) q

left join
(
    select
        cast("channel_id" as varchar) as "微端包ID",
        max("channel_name") as "微端包名称"

    from ta_ext.channel_id_41

    where "channel_type" in (
        '官方Android渠道',
        '官方Apple渠道'
    )

    group by cast("channel_id" as varchar)
) ch
    on q."微端包ID" = ch."微端包ID"

group by grouping sets
(
    (
        q."日期",
        q."微端包ID",
        q."新增类型"
    ),
    (
        q."日期",
        q."微端包ID"
    )
)

order by
    "日期",
    "微端包ID",
    case
        when "新增类型" = '端包用户' then 1
        when "新增类型" = '转端用户' then 2
        when "新增类型" = '汇总' then 3
        else 4
    end;
