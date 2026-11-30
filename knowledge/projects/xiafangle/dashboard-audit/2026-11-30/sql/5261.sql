select
    row_number() over (
        order by
            s."角色历史累计充值金额" desc,
            s."玩家ID"
    ) as "序号",

    case
        when s."流失天数" >= 1 then '已流失'
        when s."角色年龄_天" < 4 then '待观察'
        when s."行为流失风险分" >= 71.81 then '高风险'
        when s."行为流失风险分" >= 23.67 then '中风险'
        else '低风险'
    end as "综合预警等级",

    case
        when s."角色年龄_天" < 4 then '待观察'
        when s."行为流失风险分" >= 71.81 then '高风险'
        when s."行为流失风险分" >= 23.67 then '中风险'
        else '低风险'
    end as "行为风险等级",

    case
        when s."流失天数" >= 1 then '已流失'
        else '当前活跃'
    end as "当前状态",

    case
        when s."角色年龄_天" < 4 then '角色不足4日，待观察'
        else '历史窗口完整'
    end as "评分适用性",

    case
        when s."角色年龄_天" < 4 then '角色不足4日，D-1至D-3历史窗口不完整'
        else coalesce(
            nullif(
                array_join(
                    slice(
                        filter(
                            array[
                                if(s."近2日平均玩法覆盖数" <= 3.00, '玩法覆盖偏少', cast(null as varchar)),
                                if(s."近2日PVP平均次数" <= 8.50, 'PVP参与偏低', cast(null as varchar)),
                                if(s."近3日合作试炼平均次数" <= 0.67, '合作试炼参与偏低', cast(null as varchar)),
                                if(s."近3日平均在线_分钟" <= 67.89, '近3日在线偏低', cast(null as varchar)),
                                if(s."海岛近3日推进" <= 4.00, '近3日海岛推进偏少', cast(null as varchar)),
                                if(s."主线近3日推进" <= 11.00, '近3日主线推进偏少', cast(null as varchar)),
                                if(s."近2日押镖平均次数" <= 4.50, '诡都邮局押镖参与偏低', cast(null as varchar)),
                                if(s."近2日BOSS平均次数" <= 1.50, '部落BOSS参与偏低', cast(null as varchar)),
                                if(s."战力近3日增长率" <= 0.09, '近3日战力增长偏低', cast(null as varchar)),
                                if(s."近3日充值天数" <= 0, '近3日充值天数偏少', cast(null as varchar))
                            ],
                            x -> x is not null
                        ),
                        1,
                        3
                    ),
                    '；'
                ),
                ''
            ),
            '未出现明显行为风险项'
        )
    end as "主要风险原因",

    s.*

from
(
    select
        f.*,
        round(
              if(f."近2日平均玩法覆盖数" <= 3.00, 12.502805, 0)
            + if(f."近2日PVP平均次数" <= 8.50, 12.435477, 0)
            + if(f."近3日合作试炼平均次数" <= 0.67, 11.427802, 0)
            + if(f."近3日平均在线_分钟" <= 67.89, 10.364020, 0)
            + if(f."海岛近3日推进" <= 4.00, 9.751335, 0)
            + if(f."主线近3日推进" <= 11.00, 9.464069, 0)
            + if(f."近2日押镖平均次数" <= 4.50, 9.336146, 0)
            + if(f."近2日BOSS平均次数" <= 1.50, 8.741416, 0)
            + if(f."战力近3日增长率" <= 0.09, 8.045693, 0)
            + if(f."近3日充值天数" <= 0, 7.931236, 0),
            2
        ) as "行为流失风险分"
    from
    (
        select
            q.*,
            date_diff(
                'day',
                cast(q."创角时间" as date),
                q."最后活跃日期"
            ) + 1 as "角色年龄_天",

            round(
                (
                    coalesce(q."最后活跃日前1日在线时长_分钟", 0)
                  + coalesce(q."最后活跃日前2日在线时长_分钟", 0)
                  + coalesce(q."最后活跃日前3日在线时长_分钟", 0)
                ) / 3.0,
                2
            ) as "近3日平均在线_分钟",

            if(coalesce(q."最后活跃日前1日充值金额", 0) > 0, 1, 0)
          + if(coalesce(q."最后活跃日前2日充值金额", 0) > 0, 1, 0)
          + if(coalesce(q."最后活跃日前3日充值金额", 0) > 0, 1, 0)
                as "近3日充值天数",

            round(
                (
                    coalesce(q."最后活跃日前1日合作试炼次数", 0)
                  + coalesce(q."最后活跃日前2日合作试炼次数", 0)
                  + coalesce(q."最后活跃日前3日合作试炼次数", 0)
                ) / 3.0,
                2
            ) as "近3日合作试炼平均次数",

            round(
                (
                    coalesce(q."最后活跃日前1日部落BOSS参与次数", 0)
                  + coalesce(q."最后活跃日前2日部落BOSS参与次数", 0)
                ) / 2.0,
                2
            ) as "近2日BOSS平均次数",

            round(
                (
                    coalesce(q."最后活跃日前1日PVP参与次数", 0)
                  + coalesce(q."最后活跃日前2日PVP参与次数", 0)
                ) / 2.0,
                2
            ) as "近2日PVP平均次数",

            round(
                (
                    coalesce(q."最后活跃日前1日诡都邮局押镖参与次数", 0)
                  + coalesce(q."最后活跃日前2日诡都邮局押镖参与次数", 0)
                ) / 2.0,
                2
            ) as "近2日押镖平均次数",

            round(
                (
                    if(coalesce(q."最后活跃日前1日合作试炼次数", 0) > 0, 1, 0)
                  + if(coalesce(q."最后活跃日前1日部落BOSS参与次数", 0) > 0, 1, 0)
                  + if(coalesce(q."最后活跃日前1日PVP参与次数", 0) > 0, 1, 0)
                  + if(coalesce(q."最后活跃日前1日诡都邮局押镖参与次数", 0) > 0, 1, 0)
                  + if(coalesce(q."最后活跃日前2日合作试炼次数", 0) > 0, 1, 0)
                  + if(coalesce(q."最后活跃日前2日部落BOSS参与次数", 0) > 0, 1, 0)
                  + if(coalesce(q."最后活跃日前2日PVP参与次数", 0) > 0, 1, 0)
                  + if(coalesce(q."最后活跃日前2日诡都邮局押镖参与次数", 0) > 0, 1, 0)
                ) / 2.0,
                2
            ) as "近2日平均玩法覆盖数",

            case
                when q."最后活跃日最终主线ID" is not null
                 and q."最后活跃日前3日最终主线ID" is not null
                then greatest(
                    cast(q."最后活跃日最终主线ID" as double)
                  - cast(q."最后活跃日前3日最终主线ID" as double),
                    0
                )
                else 11.00
            end as "主线近3日推进",

            case
                when q."最后活跃日最终战力" is not null
                 and coalesce(cast(q."最后活跃日前3日最终战力" as double), 0) > 0
                then greatest(
                    -0.5,
                    least(
                        5.0,
                        cast(q."最后活跃日最终战力" as double)
                        / cast(q."最后活跃日前3日最终战力" as double)
                        - 1.0
                    )
                )
                else 0.22856734423544411
            end as "战力近3日增长率",

            case
                when q."最后活跃日海岛进度" is not null
                 and q."最后活跃日前3日海岛进度" is not null
                then greatest(
                    cast(q."最后活跃日海岛进度" as double)
                  - cast(q."最后活跃日前3日海岛进度" as double),
                    0
                )
                else 13.00
            end as "海岛近3日推进"

        from
        (
select
    u."#account_id" as "玩家ID",
    u."nick_name" as "玩家昵称",
    u."region_id" as "区服ID",
    u."create_role_time" as "创角时间",
    round(u.total_payment_yuan, 2) as "角色历史累计充值金额",
    l.last_active_date as "最后活跃日期",
    date_diff('day', l.last_active_date, current_date) as "流失天数",

    round(coalesce(m.online_minutes_d0, 0), 2) as "最后活跃日在线时长_分钟",
    round(coalesce(m.online_minutes_d1, 0), 2) as "最后活跃日前1日在线时长_分钟",
    round(coalesce(m.online_minutes_d2, 0), 2) as "最后活跃日前2日在线时长_分钟",
    round(coalesce(m.online_minutes_d3, 0), 2) as "最后活跃日前3日在线时长_分钟",

    m.mainline_map_d0 as "最后活跃日最终主线ID",
    m.mainline_map_d1 as "最后活跃日前1日最终主线ID",
    m.mainline_map_d2 as "最后活跃日前2日最终主线ID",
    m.mainline_map_d3 as "最后活跃日前3日最终主线ID",

    round(coalesce(m.daily_payment_d0, 0), 2) as "最后活跃日充值金额",
    round(coalesce(m.daily_payment_d1, 0), 2) as "最后活跃日前1日充值金额",
    round(coalesce(m.daily_payment_d2, 0), 2) as "最后活跃日前2日充值金额",
    round(coalesce(m.daily_payment_d3, 0), 2) as "最后活跃日前3日充值金额",

    m.power_d0 as "最后活跃日最终战力",
    m.power_d1 as "最后活跃日前1日最终战力",
    m.power_d2 as "最后活跃日前2日最终战力",
    m.power_d3 as "最后活跃日前3日最终战力",

    m.island_map_d0 as "最后活跃日海岛进度",
    m.island_map_d1 as "最后活跃日前1日海岛进度",
    m.island_map_d2 as "最后活跃日前2日海岛进度",
    m.island_map_d3 as "最后活跃日前3日海岛进度",

    coalesce(m.coop_battle_times_d0, 0) as "最后活跃日合作试炼次数",
    coalesce(m.coop_battle_times_d1, 0) as "最后活跃日前1日合作试炼次数",
    coalesce(m.coop_battle_times_d2, 0) as "最后活跃日前2日合作试炼次数",
    coalesce(m.coop_battle_times_d3, 0) as "最后活跃日前3日合作试炼次数",

    coalesce(m.boss_battle_times_d0, 0) as "最后活跃日部落BOSS参与次数",
    coalesce(m.boss_battle_times_d1, 0) as "最后活跃日前1日部落BOSS参与次数",
    coalesce(m.boss_battle_times_d2, 0) as "最后活跃日前2日部落BOSS参与次数",

    coalesce(m.pvp_times_d0, 0) as "最后活跃日PVP参与次数",
    coalesce(m.pvp_times_d1, 0) as "最后活跃日前1日PVP参与次数",
    coalesce(m.pvp_times_d2, 0) as "最后活跃日前2日PVP参与次数",

    coalesce(m.mining_times_d0, 0) as "最后活跃日矿脉争夺参与次数",
    coalesce(m.mining_times_d1, 0) as "最后活跃日前1日矿脉争夺参与次数",
    coalesce(m.mining_times_d2, 0) as "最后活跃日前2日矿脉争夺参与次数",

    coalesce(m.post_office_escort_times_d0, 0) as "最后活跃日诡都邮局押镖参与次数",
    coalesce(m.post_office_escort_times_d1, 0) as "最后活跃日前1日诡都邮局押镖参与次数",
    coalesce(m.post_office_escort_times_d2, 0) as "最后活跃日前2日诡都邮局押镖参与次数",

    round(m.diamond_balance, 2) as "最后活跃日钻石存量",
    round(m.energy_balance, 2) as "最后活跃日能量饮料存量",
    round(m.advanced_fortune_balance, 2) as "最后活跃日高级灵签存量",
    round(m.iron_balance, 2) as "最后活跃日铁锭存量"

from
(
    select
        trim(cast("#account_id" as varchar)) as "#account_id",
        "nick_name",
        "region_id",
        "create_role_time",
        coalesce(try_cast("total_payment" as double), 0) / 100.0 as total_payment_yuan
    from ta.v_user_41
    where "domain" = 'release'
      and coalesce(try_cast("total_payment" as double), 0) / 100.0 ${Number:number1}
) u

inner join
(
    select
        "#account_id",
        last_active_date
    from
    (
        select
            trim(cast("#account_id" as varchar)) as "#account_id",
            max(try_cast("$part_date" as date)) as last_active_date
        from ta.v_event_41
        where "$part_event" = 'in_out_log'
          and "domain" = 'release'
          and "$part_date" <= cast(current_date as varchar)
          and trim(cast("#account_id" as varchar)) in
              (
                  select
                      trim(cast("#account_id" as varchar))
                  from ta.v_user_41
                  where "domain" = 'release'
                    and coalesce(try_cast("total_payment" as double), 0) / 100.0 ${Number:number1}
              )
        group by
            trim(cast("#account_id" as varchar))
    ) t
) l
    on u."#account_id" = l."#account_id"

left join
(
    select
        e."#account_id",

        sum(
            case
                when e."$part_event" = 'ta_mg_hide'
                 and e.event_date = l.last_active_date
                 and e.duration_seconds > 0
                 and e.duration_seconds < 86400
                then e.duration_seconds / 60.0
                else 0
            end
        ) as online_minutes_d0,
        sum(
            case
                when e."$part_event" = 'ta_mg_hide'
                 and e.event_date = date_add('day', -1, l.last_active_date)
                 and e.duration_seconds > 0
                 and e.duration_seconds < 86400
                then e.duration_seconds / 60.0
                else 0
            end
        ) as online_minutes_d1,
        sum(
            case
                when e."$part_event" = 'ta_mg_hide'
                 and e.event_date = date_add('day', -2, l.last_active_date)
                 and e.duration_seconds > 0
                 and e.duration_seconds < 86400
                then e.duration_seconds / 60.0
                else 0
            end
        ) as online_minutes_d2,
        sum(
            case
                when e."$part_event" = 'ta_mg_hide'
                 and e.event_date = date_add('day', -3, l.last_active_date)
                 and e.duration_seconds > 0
                 and e.duration_seconds < 86400
                then e.duration_seconds / 60.0
                else 0
            end
        ) as online_minutes_d3,

        max(e.map_id) filter
        (
            where e."$part_event" in ('battle_star', 'battle_result')
              and e.battle_type = 1
              and e.event_date <= l.last_active_date
        ) as mainline_map_d0,
        max(e.map_id) filter
        (
            where e."$part_event" in ('battle_star', 'battle_result')
              and e.battle_type = 1
              and e.event_date <= date_add('day', -1, l.last_active_date)
        ) as mainline_map_d1,
        max(e.map_id) filter
        (
            where e."$part_event" in ('battle_star', 'battle_result')
              and e.battle_type = 1
              and e.event_date <= date_add('day', -2, l.last_active_date)
        ) as mainline_map_d2,
        max(e.map_id) filter
        (
            where e."$part_event" in ('battle_star', 'battle_result')
              and e.battle_type = 1
              and e.event_date <= date_add('day', -3, l.last_active_date)
        ) as mainline_map_d3,

        sum(
            case
                when e."$part_event" = 'pay_log'
                 and e.event_date = l.last_active_date
                then coalesce(e.payment, 0) / 100.0
                else 0
            end
        ) as daily_payment_d0,
        sum(
            case
                when e."$part_event" = 'pay_log'
                 and e.event_date = date_add('day', -1, l.last_active_date)
                then coalesce(e.payment, 0) / 100.0
                else 0
            end
        ) as daily_payment_d1,
        sum(
            case
                when e."$part_event" = 'pay_log'
                 and e.event_date = date_add('day', -2, l.last_active_date)
                then coalesce(e.payment, 0) / 100.0
                else 0
            end
        ) as daily_payment_d2,
        sum(
            case
                when e."$part_event" = 'pay_log'
                 and e.event_date = date_add('day', -3, l.last_active_date)
                then coalesce(e.payment, 0) / 100.0
                else 0
            end
        ) as daily_payment_d3,

        max_by(e.power_after, e."#event_time") filter
        (
            where e."$part_event" = 'change_power_log'
              and e.power_after is not null
              and e.event_date <= l.last_active_date
        ) as power_d0,
        max_by(e.power_after, e."#event_time") filter
        (
            where e."$part_event" = 'change_power_log'
              and e.power_after is not null
              and e.event_date <= date_add('day', -1, l.last_active_date)
        ) as power_d1,
        max_by(e.power_after, e."#event_time") filter
        (
            where e."$part_event" = 'change_power_log'
              and e.power_after is not null
              and e.event_date <= date_add('day', -2, l.last_active_date)
        ) as power_d2,
        max_by(e.power_after, e."#event_time") filter
        (
            where e."$part_event" = 'change_power_log'
              and e.power_after is not null
              and e.event_date <= date_add('day', -3, l.last_active_date)
        ) as power_d3,

        max(e.map_id) filter
        (
            where e."$part_event" in ('battle_star', 'battle_result')
              and e.battle_type = 3
              and e.event_date <= l.last_active_date
        ) as island_map_d0,
        max(e.map_id) filter
        (
            where e."$part_event" in ('battle_star', 'battle_result')
              and e.battle_type = 3
              and e.event_date <= date_add('day', -1, l.last_active_date)
        ) as island_map_d1,
        max(e.map_id) filter
        (
            where e."$part_event" in ('battle_star', 'battle_result')
              and e.battle_type = 3
              and e.event_date <= date_add('day', -2, l.last_active_date)
        ) as island_map_d2,
        max(e.map_id) filter
        (
            where e."$part_event" in ('battle_star', 'battle_result')
              and e.battle_type = 3
              and e.event_date <= date_add('day', -3, l.last_active_date)
        ) as island_map_d3,

        count(
            case
                when e."$part_event" = 'battle_star'
                 and e.battle_type = 8
                 and e.event_date = l.last_active_date
                then 1
            end
        ) as coop_battle_times_d0,
        count(
            case
                when e."$part_event" = 'battle_star'
                 and e.battle_type = 8
                 and e.event_date = date_add('day', -1, l.last_active_date)
                then 1
            end
        ) as coop_battle_times_d1,
        count(
            case
                when e."$part_event" = 'battle_star'
                 and e.battle_type = 8
                 and e.event_date = date_add('day', -2, l.last_active_date)
                then 1
            end
        ) as coop_battle_times_d2,
        count(
            case
                when e."$part_event" = 'battle_star'
                 and e.battle_type = 8
                 and e.event_date = date_add('day', -3, l.last_active_date)
                then 1
            end
        ) as coop_battle_times_d3,

        count(distinct case when e."$part_event" = 'boss_battle_report' and e.event_date = l.last_active_date then e.battle_uid end) as boss_battle_times_d0,
        count(distinct case when e."$part_event" = 'boss_battle_report' and e.event_date = date_add('day', -1, l.last_active_date) then e.battle_uid end) as boss_battle_times_d1,
        count(distinct case when e."$part_event" = 'boss_battle_report' and e.event_date = date_add('day', -2, l.last_active_date) then e.battle_uid end) as boss_battle_times_d2,

        count(distinct case when e."$part_event" = 'pvp_log' and e.event_date = l.last_active_date then e.battle_uid end) as pvp_times_d0,
        count(distinct case when e."$part_event" = 'pvp_log' and e.event_date = date_add('day', -1, l.last_active_date) then e.battle_uid end) as pvp_times_d1,
        count(distinct case when e."$part_event" = 'pvp_log' and e.event_date = date_add('day', -2, l.last_active_date) then e.battle_uid end) as pvp_times_d2,

        count(case when e."$part_event" = 'mining_log' and e.event_date = l.last_active_date then 1 end) as mining_times_d0,
        count(case when e."$part_event" = 'mining_log' and e.event_date = date_add('day', -1, l.last_active_date) then 1 end) as mining_times_d1,
        count(case when e."$part_event" = 'mining_log' and e.event_date = date_add('day', -2, l.last_active_date) then 1 end) as mining_times_d2,

        count(distinct case when e."$part_event" = 'post_office_escort_log' and e.event_date = l.last_active_date then e.escort_uid end) as post_office_escort_times_d0,
        count(distinct case when e."$part_event" = 'post_office_escort_log' and e.event_date = date_add('day', -1, l.last_active_date) then e.escort_uid end) as post_office_escort_times_d1,
        count(distinct case when e."$part_event" = 'post_office_escort_log' and e.event_date = date_add('day', -2, l.last_active_date) then e.escort_uid end) as post_office_escort_times_d2,

        max_by(e.item_result, e."#event_time") filter
        (
            where e."$part_event" = 'money_log'
              and e.item_id = 1
              and e.item_result is not null
              and e.event_date <= l.last_active_date
        ) as diamond_balance,
        max_by(e.item_result, e."#event_time") filter
        (
            where e."$part_event" = 'money_log'
              and e.item_id = 3
              and e.item_result is not null
              and e.event_date <= l.last_active_date
        ) as energy_balance,
        max_by(e.item_result, e."#event_time") filter
        (
            where e."$part_event" = 'item_log'
              and e.item_id = 1000006
              and e.item_result is not null
              and e.event_date <= l.last_active_date
        ) as advanced_fortune_balance,
        max_by(e.item_result, e."#event_time") filter
        (
            where e."$part_event" = 'item_log'
              and e.item_id = 1000103
              and e.item_result is not null
              and e.event_date <= l.last_active_date
        ) as iron_balance

    from
    (
        select
            trim(cast("#account_id" as varchar)) as "#account_id",
            "$part_event",
            try_cast("$part_date" as date) as event_date,
            "#event_time",
            try_cast("#duration" as double) as duration_seconds,
            try_cast("battle_type" as bigint) as battle_type,
            try_cast("map_id" as bigint) as map_id,
            try_cast("payment" as double) as payment,
            try_cast("after" as double) as power_after,
            cast("battle_uid" as varchar) as battle_uid,
            cast("escort_uid" as varchar) as escort_uid,
            try_cast("item_id" as bigint) as item_id,
            try_cast("item_result" as double) as item_result
        from ta.v_event_41
        where "$part_event" in
              (
                  'ta_mg_hide',
                  'battle_star',
                  'battle_result',
                  'pay_log',
                  'change_power_log',
                  'boss_battle_report',
                  'pvp_log',
                  'mining_log',
                  'post_office_escort_log',
                  'money_log',
                  'item_log'
              )
          and "domain" = 'release'
          and "$part_date" <= cast(current_date as varchar)
          and trim(cast("#account_id" as varchar)) in
              (
                  select
                      trim(cast("#account_id" as varchar))
                  from ta.v_user_41
                  where "domain" = 'release'
                    and coalesce(try_cast("total_payment" as double), 0) / 100.0 ${Number:number1}
              )
    ) e

    inner join
    (
        select
            "#account_id",
            last_active_date
        from
        (
            select
                trim(cast("#account_id" as varchar)) as "#account_id",
                max(try_cast("$part_date" as date)) as last_active_date
            from ta.v_event_41
            where "$part_event" = 'in_out_log'
              and "domain" = 'release'
              and "$part_date" <= cast(current_date as varchar)
              and trim(cast("#account_id" as varchar)) in
                  (
                      select
                          trim(cast("#account_id" as varchar))
                      from ta.v_user_41
                      where "domain" = 'release'
                        and coalesce(try_cast("total_payment" as double), 0) / 100.0 ${Number:number1}
                  )
            group by
                trim(cast("#account_id" as varchar))
        ) t
    ) l
        on e."#account_id" = l."#account_id"
       and e.event_date <= l.last_active_date

    group by
        e."#account_id",
        l.last_active_date
) m
    on u."#account_id" = m."#account_id"

        ) q
    ) f
) s

order by
    s."角色历史累计充值金额" desc,
    s."玩家ID"