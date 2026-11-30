
with
-- 1. 千抽奖励节点配置：101档
reward_nodes as (
    select      t.map_id,
                t.node_no
    from        unnest(
                    concat(
                        array[
                            10001,10003,10008,10013,
                            10018,10023,10030
                        ],
                        sequence(10040,10970,10)
                    )
                ) with ordinality as t(map_id,node_no)
),

-- 2. 玩家最大通关关卡
pass_max as (
    select      cast(e."#account_id" as varchar) role_id,
                max(try_cast(e.map_id as bigint)) max_map_id

    from        ta.v_event_51 e

    where       e."$part_event" = 'battle_result'
                and e.domain = 'release'
                and try_cast(e.region_id as bigint) < 1000
                and e.battle_result = '胜利'
                and e.battle_type_name in (
                    '引导关卡','主线关卡'
                )
                and try_cast(e.map_id as bigint)
                    between 10001 and 11000
                and e."#account_id" is not null
                and ${PartDate:date1}

    group by    1
),

-- 3. 按最大通关进度计算可领取奖励
reward_progress as (
    select      p.role_id,
                p.max_map_id,

                count(n.node_no) available_nodes,

                max(n.node_no) max_reward_no,

                max_by(
                    n.map_id,
                    n.node_no
                ) max_reward_map_id

    from        pass_max p

    left join   reward_nodes n
        on n.map_id <= p.max_map_id

    group by    1,2
),

-- 4. 读取实际千抽奖励领取记录
claim_detail as (
    select distinct
                cast(e."#account_id" as varchar) role_id,
                e."$part_date",
                e."#event_time" event_time,
                try_cast(e.item_num as double) item_num

    from        ta.v_event_51 e

    where       e."$part_event" in (
                    'item_log','money_log'
                )
                and e.domain = 'release'
                and try_cast(e.region_id as bigint) < 1000
                and e.change_reason = '千抽奖励领取'
                and try_cast(e.item_id as bigint) = 102
                and try_cast(e.item_num as double) > 0
                and e."#account_id" is not null
                and ${PartDate:date1}
),

-- 5. 玩家实际领取总数量
claim_total as (
    select      role_id,
                sum(item_num) claimed_num,
                count(*) claim_times

    from        claim_detail

    group by    1
),

-- 6. 合并通关和领取玩家
role_summary as (
    select      coalesce(p.role_id,c.role_id) role_id,

                p.max_map_id,

                coalesce(p.available_nodes,0) available_nodes,

                p.max_reward_no,

                p.max_reward_map_id,

                coalesce(c.claimed_num,0) claimed_num,

                coalesce(c.claim_times,0) claim_times

    from        reward_progress p

    full join   claim_total c
        on p.role_id = c.role_id
)

-- 7. 最终角色明细
select      r.role_id "角色ID",

            -- 最大通关关卡
            case
                when r.max_map_id is null then '无通关记录'
                when r.max_map_id <= 10003 then
                    concat(
                        '1-',
                        cast(r.max_map_id-10000 as varchar)
                    )
                when r.max_map_id <= 10008 then
                    concat(
                        '2-',
                        cast(r.max_map_id-10003 as varchar)
                    )
                when r.max_map_id <= 10013 then
                    concat(
                        '3-',
                        cast(r.max_map_id-10008 as varchar)
                    )
                when r.max_map_id <= 10018 then
                    concat(
                        '4-',
                        cast(r.max_map_id-10013 as varchar)
                    )
                when r.max_map_id <= 10023 then
                    concat(
                        '5-',
                        cast(r.max_map_id-10018 as varchar)
                    )
                when r.max_map_id <= 10030 then
                    concat(
                        '6-',
                        cast(r.max_map_id-10023 as varchar)
                    )
                else
                    concat(
                        cast(
                            7+(r.max_map_id-10031)/10
                            as varchar
                        ),
                        '-',
                        cast(
                            1+mod(r.max_map_id-10031,10)
                            as varchar
                        )
                    )
            end "最大通关关卡名称",

            r.max_map_id "最大通关关卡ID",

            -- 理论奖励
            102 "奖励道具ID",

            r.available_nodes "理论可领取档位数",

            cast(
                r.available_nodes*10 as bigint
            ) "理论可领取数量",

            -- 实际领取
            cast(
                r.claimed_num as bigint
            ) "已经领取数量",

            r.claim_times "领取记录次数",

            cast(
                greatest(
                    r.available_nodes*10-r.claimed_num,
                    0
                ) as bigint
            ) "理论剩余可领取数量",

            -- 最高奖励档位
            coalesce(
                r.max_reward_no,0
            ) "最高达成奖励档位",

            r.max_reward_map_id "最高奖励节点关卡ID",

            case
                when r.max_reward_map_id is null
                    then '未达成奖励节点'
                when r.max_reward_map_id = 10001
                    then '通关1-1'
                when r.max_reward_map_id = 10003
                    then '通关1-3'
                when r.max_reward_map_id = 10008
                    then '通关第2章'
                when r.max_reward_map_id = 10013
                    then '通关第3章'
                when r.max_reward_map_id = 10018
                    then '通关第4章'
                when r.max_reward_map_id = 10023
                    then '通关第5章'
                when r.max_reward_map_id = 10030
                    then '通关第6章'
                else
                    concat(
                        '通关第',
                        cast(
                            7+(r.max_reward_map_id-10040)/10
                            as varchar
                        ),
                        '章'
                    )
            end "最高奖励档位名称",

            -- 根据领取数量推定最高档位领取状态
            case
                when r.max_reward_no is null
                    then '未达成'
                when r.claimed_num >= r.max_reward_no*10
                    then '已领取'
                else '未领取'
            end "最高档位是否已领取（推定）",

            case
                when r.available_nodes = 0 then null
                else round(
                    r.claimed_num * 1.0000
                    / nullif(r.available_nodes*10,0),
                    4
                )
            end "奖励领取完成率"

from        role_summary r

order by    r.max_map_id desc nulls last,
            r.role_id
