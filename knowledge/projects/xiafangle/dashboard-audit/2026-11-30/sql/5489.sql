select
    row_number() over(
        order by q.group_type_id,q."分组ID"
    ) "序号",

    q."日期",
    q."跨服类型",
    q."分组ID",

    q."活跃区服数量",
    q."活跃服务器ID列表",

    q."活跃玩家数量",
    q."活跃部落数量",

    round(
        q.total_cumulative_payment
        / nullif(q."活跃玩家数量",0),
        2
    ) "人均累计付费",

    round(
        q.total_3day_payment
        / nullif(q."活跃玩家数量",0),
        2
    ) "最近3天人均充值",

    q."区服平均战力",

    round(
        case
            when cardinality(q.power_array) >= 1
            then element_at(
                q.power_array,
                cardinality(q.power_array)
            )
        end,
        2
    ) "TOP1战力",

    round(
        case
            when cardinality(q.power_array) >= 2
            then element_at(
                q.power_array,
                cardinality(q.power_array) - 1
            )
        end,
        2
    ) "TOP2战力",

    round(
        case
            when cardinality(q.power_array) >= 3
            then element_at(
                q.power_array,
                cardinality(q.power_array) - 2
            )
        end,
        2
    ) "TOP3战力",

    round(
        case
            when cardinality(q.power_array) >= 1
            then element_at(
                q.power_array,
                1
            )
        end,
        2
    ) "P0战力",

    round(
        case
            when cardinality(q.power_array) >= 1
            then element_at(
                q.power_array,
                greatest(
                    1,
                    cast(
                        ceil(
                            cardinality(q.power_array) * 0.25
                        ) as integer
                    )
                )
            )
        end,
        2
    ) "P25战力",

    round(
        case
            when cardinality(q.power_array) >= 1
            then element_at(
                q.power_array,
                greatest(
                    1,
                    cast(
                        ceil(
                            cardinality(q.power_array) * 0.50
                        ) as integer
                    )
                )
            )
        end,
        2
    ) "P50战力",

    round(
        case
            when cardinality(q.power_array) >= 1
            then element_at(
                q.power_array,
                greatest(
                    1,
                    cast(
                        ceil(
                            cardinality(q.power_array) * 0.75
                        ) as integer
                    )
                )
            )
        end,
        2
    ) "P75战力",

    round(
        case
            when cardinality(q.power_array) >= 1
            then element_at(
                q.power_array,
                cardinality(q.power_array)
            )
        end,
        2
    ) "P100战力"

from
(
    select
        s."日期",
        s.group_type_id,
        s."跨服类型",
        s."分组ID",

        count(*) "活跃区服数量",

        array_sort(
            array_agg(s.region_id)
        ) "活跃服务器ID列表",

        sum(
            s.active_player_cnt
        ) "活跃玩家数量",

        sum(
            s.active_clan_cnt
        ) "活跃部落数量",

        sum(
            s.server_cumulative_payment
        ) total_cumulative_payment,

        sum(
            s.server_3day_payment
        ) total_3day_payment,

        round(
            avg(s.server_avg_power),
            2
        ) "区服平均战力",

        array_sort(
            flatten(
                array_agg(
                    s.player_power_array
                )
            )
        ) power_array

    from
    (
        select
            a."日期",
            rg.group_type_id,
            rg."跨服类型",
            rg."分组ID",
            rg.region_id,

            count(
                distinct a."#account_id"
            ) active_player_cnt,

            count(
                distinct case
                    when a.clan_uid is not null
                        and a.clan_uid <> ''
                        and a.clan_uid <> '0'
                    then a.clan_uid
                end
            ) active_clan_cnt,

            avg(
                a.player_power
            ) server_avg_power,

            sum(
                coalesce(
                    p.cumulative_payment,
                    0
                )
            ) server_cumulative_payment,

            sum(
                coalesce(
                    p.payment_3day,
                    0
                )
            ) server_3day_payment,

            coalesce(
                array_agg(
                    a.player_power
                ) filter(
                    where a.player_power is not null
                ),
                cast(
                    array[] as array(double)
                )
            ) player_power_array

        from
        (
            select
                "$part_date" "日期",

                try_cast(
                    region_id as bigint
                ) region_id,

                cast(
                    "#account_id" as varchar
                ) "#account_id",

                max_by(
                    cast(
                        clan_uid as varchar
                    ),
                    "#event_time"
                ) clan_uid,

                max_by(
                    try_cast(
                        power as double
                    ),
                    "#event_time"
                ) player_power

            from
                ta.v_event_41

            where
                "$part_event" = 'in_out_log'

                and "$part_date" = cast(
                    date_add(
                        'day',
                        -1,
                        current_date
                    ) as varchar
                )

                and "#account_id" is not null
                and region_id is not null

            group by
                1,2,3
        ) a

        inner join
        (
            select
                "$part_date" "日期",

                try_cast(
                    region_id as bigint
                ) region_id,

                try_cast(
                    group_type as bigint
                ) group_type_id,

                case
                    when try_cast(group_type as bigint) = 1 then '跨服聊天'
                    when try_cast(group_type as bigint) = 2 then '跨服活动'
                    when try_cast(group_type as bigint) = 3 then '竞技场'
                    when try_cast(group_type as bigint) = 4 then '矿脉'
                    when try_cast(group_type as bigint) = 5 then '公会boss'
                    when try_cast(group_type as bigint) = 6 then '合作试炼'
                    when try_cast(group_type as bigint) = 7 then '诡都邮局'
                    when try_cast(group_type as bigint) = 8 then '公会对决'
                    else concat(
                        '其他_',
                        cast(
                            try_cast(
                                group_type as bigint
                            ) as varchar
                        )
                    )
                end "跨服类型",

                try_cast(
                    group_id as bigint
                ) "分组ID"

            from
                ta.v_event_41

            where
                "$part_event" = 'region_group_log'
                and region_id is not null
                and group_type is not null
                and group_id is not null

            group by
                1,2,3,4,5
        ) rg
            on a."日期" = rg."日期"
            and a.region_id = rg.region_id

        left join
        (
            select
                cast(
                    "#account_id" as varchar
                ) "#account_id",

                /* 截至昨天的全历史累计充值 */
                sum(
                    try_cast(
                        payment as double
                    ) / 100
                ) cumulative_payment,

                /* 昨天 + 前天 + 大前天 */
                sum(
                    case
                        when "$part_date" between
                            cast(
                                date_add(
                                    'day',
                                    -3,
                                    current_date
                                ) as varchar
                            )
                            and
                            cast(
                                date_add(
                                    'day',
                                    -1,
                                    current_date
                                ) as varchar
                            )
                        then try_cast(
                            payment as double
                        ) / 100
                        else 0
                    end
                ) payment_3day

            from
                ta.v_event_41

            where
                "$part_event" = 'pay_log'

                and try_cast(
                    payment as double
                ) > 0

                /* 这里没有起始日期，查询全部历史 */
                and "$part_date" <= cast(
                    date_add(
                        'day',
                        -1,
                        current_date
                    ) as varchar
                )

                and "#account_id" is not null

            group by
                1
        ) p
            on a."#account_id" = p."#account_id"

        group by
            1,2,3,4,5
    ) s

    group by
        1,2,3,4
) q

order by
    q.group_type_id,
    q."分组ID"