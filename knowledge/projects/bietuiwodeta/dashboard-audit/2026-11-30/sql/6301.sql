
with
-- 1. 所选日期内的战令相关数据
role_data as (
    select      cast(e."#account_id" as varchar) role_id,

                -- 2012累计获取数量
                sum(
                    case
                        when e."$part_event" in ('item_log','money_log')
                         and try_cast(e.item_id as bigint) = 2012
                         and try_cast(e.change_type as double) = 1
                         and try_cast(e.item_num as double) > 0
                        then try_cast(e.item_num as double)
                        else 0
                    end
                ) total_2012,

                -- 道具8012
                sum(
                    case
                        when e.change_reason = '战令奖励领取'
                         and try_cast(e.item_id as bigint) = 8012
                         and try_cast(e.item_num as double) > 0
                        then try_cast(e.item_num as double)
                        else 0
                    end
                ) item_8012,

                -- 道具321
                sum(
                    case
                        when e.change_reason = '战令奖励领取'
                         and try_cast(e.item_id as bigint) = 321
                         and try_cast(e.item_num as double) > 0
                        then try_cast(e.item_num as double)
                        else 0
                    end
                ) item_321,

                -- 道具8011
                sum(
                    case
                        when e.change_reason = '战令奖励领取'
                         and try_cast(e.item_id as bigint) = 8011
                         and try_cast(e.item_num as double) > 0
                        then try_cast(e.item_num as double)
                        else 0
                    end
                ) item_8011,

                -- 道具1
                sum(
                    case
                        when e.change_reason = '战令奖励领取'
                         and try_cast(e.item_id as bigint) = 1
                         and try_cast(e.item_num as double) > 0
                        then try_cast(e.item_num as double)
                        else 0
                    end
                ) item_1,

                -- 道具30
                sum(
                    case
                        when e.change_reason = '战令奖励领取'
                         and try_cast(e.item_id as bigint) = 30
                         and try_cast(e.item_num as double) > 0
                        then try_cast(e.item_num as double)
                        else 0
                    end
                ) item_30

    from        ta.v_event_51 e

    where       e.domain = 'release'
                and try_cast(e.region_id as bigint) < 1000
                and e."#account_id" is not null
                and ${PartDate:date1}

                and (
                    (
                        e."$part_event" in ('item_log','money_log')
                        and (
                            try_cast(e.item_id as bigint) = 2012
                            or (
                                e.change_reason = '战令奖励领取'
                                and try_cast(e.item_id as bigint)
                                    in (8012,321,8011,1,30)
                            )
                        )
                    )
                    or (
                        e."$part_event" = 'pay_log'
                        and e.product_name = '竞技场战令(首轮）'
                        and try_cast(e.payment as double) > 0
                    )
                )

    group by    1
),

-- 2. 历史是否购买战令
pass_pay as (
    select      cast(e."#account_id" as varchar) role_id

    from        ta.v_event_51 e

    where       e."$part_event" = 'pay_log'
                and e.domain = 'release'
                and try_cast(e.region_id as bigint) < 1000
                and e.product_name = '竞技场战令(首轮）'
                and try_cast(e.payment as double) > 0
                and e."#account_id" is not null

    group by    1
)

-- 3. 最终角色明细
select      r.role_id "角色ID",

            least(
                15,
                cast(
                    floor(coalesce(r.total_2012,0)/60)
                    as bigint
                )
            ) "战令等级",

            case
                when p.role_id is not null then '已购买'
                else '未购买'
            end "是否购买战令",

            cast(coalesce(r.item_8012,0) as bigint)
                "道具8012获取数量",

            cast(coalesce(r.item_321,0) as bigint)
                "道具321获取数量",

            cast(coalesce(r.item_8011,0) as bigint)
                "道具8011获取数量",

            cast(coalesce(r.item_1,0) as bigint)
                "道具1获取数量",

            cast(coalesce(r.item_30,0) as bigint)
                "道具30获取数量"

from        role_data r

left join   pass_pay p
    on r.role_id = p.role_id

order by    2 desc,1
