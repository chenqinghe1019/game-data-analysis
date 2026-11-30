select
    a."新增日期",
    a.active_channel,

    count(
        distinct if(
            a.first_pay_days = 1,
            a.player_identity,
            null
        )
    ) "新增首日付费",

    cast(
        cast(
            coalesce(
                count(
                    distinct if(
                        a.first_pay_days <= 2
                        and a.login_days = 2,
                        a.player_identity,
                        null
                    )
                ) * 100.0000
                / nullif(
                    count(
                        distinct if(
                            a.first_pay_days <= 2,
                            a.player_identity,
                            null
                        )
                    ),
                    0
                ),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "2留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 3 and a.login_days = 3, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 3, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "3留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 4 and a.login_days = 4, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 4, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "4留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 5 and a.login_days = 5, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 5, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "5留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 6 and a.login_days = 6, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 6, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "6留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 7 and a.login_days = 7, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 7, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "7留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 8 and a.login_days = 8, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 8, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "8留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 9 and a.login_days = 9, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 9, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "9留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 10 and a.login_days = 10, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 10, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "10留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 11 and a.login_days = 11, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 11, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "11留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 12 and a.login_days = 12, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 12, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "12留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 13 and a.login_days = 13, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 13, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "13留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 14 and a.login_days = 14, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 14, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "14留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 21 and a.login_days = 21, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 21, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "21留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 30 and a.login_days = 30, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 30, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "30留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 45 and a.login_days = 45, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 45, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "45留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 60 and a.login_days = 60, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 60, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "60留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 75 and a.login_days = 75, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 75, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "75留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 90 and a.login_days = 90, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 90, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "90留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 105 and a.login_days = 105, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 105, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "105留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 120 and a.login_days = 120, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 120, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "120留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 135 and a.login_days = 135, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 135, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "135留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 150 and a.login_days = 150, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 150, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "150留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 180 and a.login_days = 180, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 180, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "180留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 210 and a.login_days = 210, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 210, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "210留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 240 and a.login_days = 240, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 240, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "240留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 270 and a.login_days = 270, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 270, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "270留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 300 and a.login_days = 300, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 300, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "300留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 330 and a.login_days = 330, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 330, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "330留",

    cast(
        cast(
            coalesce(
                count(distinct if(a.first_pay_days <= 360 and a.login_days = 360, a.player_identity, null)) * 100.0000
                / nullif(count(distinct if(a.first_pay_days <= 360, a.player_identity, null)), 0),
                0
            ) as decimal(18,2)
        ) as varchar
    ) || '%' "360留"

from
(
    select
        u."新增日期",
        u.active_channel,
        u.player_identity,

        date_diff(
            'day',
            u."新增日期",
            p.first_pay_date
        ) + 1 first_pay_days,

        date_diff(
            'day',
            u."新增日期",
            l.login_date
        ) + 1 login_days

    from
    (
        select
            cohort_raw."新增日期",
            cohort_raw."$part_date",
            cohort_raw.active_channel,
            cohort_raw.ad_platform,
            cohort_raw.player_identity

        from
        (
            select distinct
                date(user_window.openid_create_role) "新增日期",

                cast(
                    date(user_window.openid_create_role)
                    as varchar
                ) "$part_date",

                user_window.active_channel,
                user_window.ad_platform,
                user_window.player_identity

            from
            (
                select
                    cast(u."#account_id" as varchar) account_id,

                    coalesce(
                        nullif(
                            trim(cast(u."open_id" as varchar)),
                            ''
                        ),
                        nullif(
                            trim(cast(u."nb_open_id" as varchar)),
                            ''
                        ),
                        concat(
                            '__account__',
                            cast(u."#account_id" as varchar)
                        )
                    ) player_identity,

                    min(u."create_role_time") over(
                        partition by
                            coalesce(
                                nullif(
                                    trim(cast(u."open_id" as varchar)),
                                    ''
                                ),
                                nullif(
                                    trim(cast(u."nb_open_id" as varchar)),
                                    ''
                                ),
                                concat(
                                    '__account__',
                                    cast(u."#account_id" as varchar)
                                )
                            )
                    ) openid_create_role,

                    first_value(
                        coalesce(
                            nullif(
                                trim(cast(u."channel_id" as varchar)),
                                ''
                            ),
                            '2'
                        )
                    ) over(
                        partition by
                            coalesce(
                                nullif(
                                    trim(cast(u."open_id" as varchar)),
                                    ''
                                ),
                                nullif(
                                    trim(cast(u."nb_open_id" as varchar)),
                                    ''
                                ),
                                concat(
                                    '__account__',
                                    cast(u."#account_id" as varchar)
                                )
                            )
                        order by
                            u."create_role_time",
                            cast(u."#account_id" as varchar)
                        rows between unbounded preceding
                            and unbounded following
                    ) active_channel,

                    first_value(
                        coalesce(
                            nullif(
                                trim(cast(u."ad_platform" as varchar)),
                                ''
                            ),
                            '自然量'
                        )
                    ) over(
                        partition by
                            coalesce(
                                nullif(
                                    trim(cast(u."open_id" as varchar)),
                                    ''
                                ),
                                nullif(
                                    trim(cast(u."nb_open_id" as varchar)),
                                    ''
                                ),
                                concat(
                                    '__account__',
                                    cast(u."#account_id" as varchar)
                                )
                            )
                        order by
                            u."create_role_time",
                            cast(u."#account_id" as varchar)
                        rows between unbounded preceding
                            and unbounded following
                    ) ad_platform

                from ta.v_user_41 u

                where u."domain" = 'release'
                  and u."#account_id" is not null
                  and u."create_role_time" is not null
            ) user_window
        ) cohort_raw

        where ${PartDate:date}
          and cohort_raw.ad_platform${Text:text4}
          and cohort_raw.active_channel${Text:text5}
    ) u

    inner join
    (
        select
            pay_user.player_identity,
            min(pay_event.pay_date) first_pay_date

        from
        (
            select distinct
                cast(u."#account_id" as varchar) account_id,

                coalesce(
                    nullif(
                        trim(cast(u."open_id" as varchar)),
                        ''
                    ),
                    nullif(
                        trim(cast(u."nb_open_id" as varchar)),
                        ''
                    ),
                    concat(
                        '__account__',
                        cast(u."#account_id" as varchar)
                    )
                ) player_identity

            from ta.v_user_41 u

            where u."domain" = 'release'
              and u."#account_id" is not null
        ) pay_user

        inner join
        (
            select
                cast(e."#account_id" as varchar) account_id,
                date(e."#event_time") pay_date

            from ta.v_event_41 e

            where e."$part_event" = 'pay_log'
              and ${PartDate:date6}
              and e."domain" = 'release'
              and e."#account_id" is not null
              and coalesce(
                    try_cast(e."payment" as double),
                    0
                  ) > 0
        ) pay_event
            on pay_user.account_id = pay_event.account_id

        group by
            pay_user.player_identity
    ) p
        on u.player_identity = p.player_identity
       and p.first_pay_date >= u."新增日期"
       and p.first_pay_date
           <= date_add('day', 359, u."新增日期")

    left join
    (
        select distinct
            login_user.player_identity,
            login_event.login_date

        from
        (
            select distinct
                cast(u."#account_id" as varchar) account_id,

                coalesce(
                    nullif(
                        trim(cast(u."open_id" as varchar)),
                        ''
                    ),
                    nullif(
                        trim(cast(u."nb_open_id" as varchar)),
                        ''
                    ),
                    concat(
                        '__account__',
                        cast(u."#account_id" as varchar)
                    )
                ) player_identity

            from ta.v_user_41 u

            where u."domain" = 'release'
              and u."#account_id" is not null
        ) login_user

        inner join
        (
            select
                cast(e."#account_id" as varchar) account_id,
                date(e."#event_time") login_date

            from ta.v_event_41 e

            where e."$part_event" = 'in_out_log'
              and ${PartDate:date6}
              and e."domain" = 'release'
              and e."#account_id" is not null
        ) login_event
            on login_user.account_id = login_event.account_id
    ) l
        on u.player_identity = l.player_identity
       and l.login_date >= u."新增日期"
       and l.login_date
           <= date_add('day', 359, u."新增日期")
) a

group by
    a."新增日期",
    a.active_channel

order by
    a."新增日期",
    a.active_channel