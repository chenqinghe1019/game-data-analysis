
with
-- 1. 活动天数参数
activity_param as (
    select
        min(day_num) start_day,
        max(day_num) end_day
    from unnest(sequence(1, 1000)) as t(day_num)
    where day_num ${Selector:selector2}
),

-- 2. 统计日期范围
stats_period as (
    select
        min(cast("$part_date" as date)) start_date,
        max(cast("$part_date" as date)) end_date
    from ta.v_event_41
    where ${PartDate:date2}
),

-- 3. 玩家开服日期
user_server as (
    select
        cast("#account_id" as varchar) account_id,
        min(date(server_open_time)) server_open_date
    from ta.v_user_41
    where domain = 'release'
      and "#account_id" is not null
      and server_open_time is not null
    group by 1
),

-- 4. 活动活跃玩家与实际时间窗口
activity_users as (
    select distinct
        u.account_id,

        cast(
            greatest(
                date_add(
                    'day',
                    cast(p.start_day - 1 as integer),
                    u.server_open_date
                ),
                s.start_date
            ) as timestamp
        ) activity_start,

        cast(
            case
                when p.end_day = 1000
                    then date_add(
                        'day', 1, s.end_date
                    )
                else least(
                    date_add(
                        'day',
                        cast(p.end_day as integer),
                        u.server_open_date
                    ),
                    date_add(
                        'day', 1, s.end_date
                    )
                )
            end as timestamp
        ) activity_end

    from ta.v_event_41 a

    inner join user_server u
        on cast(a."#account_id" as varchar)
           = u.account_id

    cross join activity_param p
    cross join stats_period s

    where ${PartDate:date2}
      and a."$part_event" = 'in_out_log'
      and a.domain = 'release'
      and a."#account_id" is not null
      and p.start_day is not null

      and (
          date_diff(
              'day',
              u.server_open_date,
              date(a."#event_time")
          ) + 1
      ) ${Selector:selector2}
),

-- 5. 玩家活动期间累计消耗钻石
-- 已确认item_num为负数
-- 使用负的累计值转为正消耗量
diamond_spend as (
    select
        u.account_id,

        -sum(
            coalesce(
                try_cast(e.item_num as double),
                0
            )
        ) diamonds_spent

    from activity_users u

    inner join ta.v_event_41 e
        on cast(e."#account_id" as varchar)
           = u.account_id
       and e."#event_time" >= u.activity_start
       and e."#event_time" < u.activity_end

    where ${PartDate:date2}
      and e."$part_event" = 'money_log'
      and e.domain = 'release'

      and try_cast(
          e.change_type as bigint
      ) = 2

      and (
          try_cast(e.item_id as bigint) = 1
          or cast(e.item_name as varchar) = '钻石'
      )

    group by 1
),

-- 6. 按累计消钻计算档位
tier_base as (
    select
        account_id,
        diamonds_spent,

        case
            when diamonds_spent <= 100000
                then cast(
                    ceil(diamonds_spent / 10000.0)
                    as bigint
                )
            else
                10 + cast(
                    ceil(
                        (diamonds_spent - 100000)
                        / 50000.0
                    ) as bigint
                )
        end tier_no

    from diamond_spend

    where diamonds_spent > 0
),

-- 7. 生成钻石消耗分层名称
tier_users as (
    select
        account_id,
        diamonds_spent,
        tier_no,

        concat(
            '(',
            cast(
                case
                    when tier_no <= 10
                        then tier_no - 1
                    else
                        10 + (tier_no - 11) * 5
                end as varchar
            ),
            '万,',
            cast(
                case
                    when tier_no <= 10
                        then tier_no
                    else
                        10 + (tier_no - 10) * 5
                end as varchar
            ),
            '万]'
        ) tier_name

    from tier_base
),

-- 8. 每个消钻档位总人数
tier_counts as (
    select
        tier_no,
        tier_name,
        count(distinct account_id) tier_user_count
    from tier_users
    group by 1, 2
),

-- 9. 各消钻档位商店商品获得
goods_stats as (
    select
        t.tier_no,

        case
            when e."$part_event" = 'item_log'
                then '道具'
            when e."$part_event" = 'money_log'
                then '货币'
        end resource_type,

        cast(e.item_id as varchar) item_id,

        coalesce(
            nullif(
                trim(
                    cast(e.item_name as varchar)
                ),
                ''
            ),
            '未知商品'
        ) item_name,

        count(
            distinct t.account_id
        ) buyer_count,

        sum(
            coalesce(
                try_cast(e.item_num as double),
                0
            )
        ) acquired_quantity

    from tier_users t

    inner join activity_users u
        on t.account_id = u.account_id

    inner join ta.v_event_41 e
        on cast(e."#account_id" as varchar)
           = t.account_id
       and e."#event_time" >= u.activity_start
       and e."#event_time" < u.activity_end

    where ${PartDate:date2}
      and e.domain = 'release'

      and e."$part_event" in (
          'item_log',
          'money_log'
      )

      and try_cast(
          e.change_type as bigint
      ) = 1

      and try_cast(
          e.change_reason as bigint
      ) ${Selector:selector4}

      and e.item_id is not null

    group by
        1, 2, 3, 4
)

-- 10. 最终统计
select
    row_number() over (
        order by
            c.tier_no,
            g.resource_type,
            g.item_id,
            g.item_name
    ) "序号",

    c.tier_name "钻石消耗分层",

    c.tier_user_count "消钻分层人数",

    coalesce(
        g.resource_type,
        '无匹配商品获得'
    ) "资源类型",

    g.item_id "商品ID",

    g.item_name "商品名称",

    round(
        coalesce(g.acquired_quantity, 0),
        2
    ) "获得数量",

    coalesce(
        g.buyer_count, 0
    ) "购买人数",

    round(
        coalesce(g.buyer_count, 0) * 1.0000
        / nullif(c.tier_user_count, 0),
        4
    ) "购买人数占比（分层内）",

    round(
        coalesce(g.acquired_quantity, 0) * 1.0000
        / nullif(g.buyer_count, 0),
        2
    ) "人均获得数量"

from tier_counts c

left join goods_stats g
    on c.tier_no = g.tier_no

order by
    c.tier_no,
    g.resource_type,
    g.item_id,
    g.item_name;
