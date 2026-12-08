# 项目 41：礼包项与原生留存导出

status: current
verified_on: 2026-12-08
scope: 指定源报表的复现规则；使用前回读线上当前定义

## 礼包购买情况（含代币支付）-首日分析

入口：[看板 1853](https://ta-data.feiyu.com/#/panel/panel/41_1853_0)，原生事件分析报表 5107。

| 内容 | 本次核对的字段/规则 |
| --- | --- |
| 付费人数 | `pay_log` 触发用户数，`taIdMeasure=#user_id`；本报表没有额外的金额 >0 条件，不擅自添加 |
| cohort | 用户属性 `create_role_time`（timestamp），按完整创角月份圈人 |
| 首次激活渠道 | 条件标签 `tag_20260907_1`，`玩家首次激活渠道名称`；精确值为“抖音小游戏”/“微信小游戏”，不是直接替换为 active_channel 维表 |
| 默认排除 | `内充用户v2`（本次 `cohort_20260705_114557`）不属于分群；使用前核对当前规则 |
| 创角日龄 | `#vp@active_days_create` = `date_diff('day',date(ta_u.create_role_time),date(#event_time))`，0 起算 |
| 另两个易混字段 | `#vp@create_role_days` 按创角 +1；`#vp@server_open_days` 按 server_open_time +1 |
| 商品维度 | `#vp@product_id_name@product_type_two` / 原始 `product_name` / `#vp@product_id_name@price` |
| 商品关联键 | `concat(cast(cast(product_id as int) as varchar),product_name)`，不按相似名称归并 |

5107 在本次读取时保存的是“开服天数（默认+1）<=20”及该字段分组。用户要求**创角天数 0～6**时，在临时分析里同时替换筛选和分组为 `active_days_create`，限制 0～6，分组选择离散数字。该调整是本次复现需求，不表示源报表已经修改；本次未保存源报表。

## 含代币金额的隐藏条件

付费金额沿用 5107 原生公式：

`pay_log.礼包价格_商品ID+昵称.总和 + pay_log.支付金额_含代币消耗.总和`

其中**价格总和分支**有独立条件 `#vp@payment_all_exclude_coupon = 0`；实际金额分支无这个附加条件。公共条件为礼包小类不等于“代金券”。不能删掉分支条件，也不能改成无条件 price+actual，否则现金订单可能重复计价。人数指标同样排代金券，不能套另一份付费率指标的正金额筛选。

`payment_all_exclude_coupon` 的已有定义见 [付费率含代币说明](../../../.codex/skills/thinkingdata-analysis/references/xiafangle-payment-rate.md)：非钻石直充归0；其余先用正现金 payment/100，否则正 token_payment/100，否则0。完整价格维表的单位和未匹配补值本次未重新查全，因此保留源价格，不自行补价或因名字里写“30元”就改成30。

## 取数与输出

- 10月 cohort：2026-10-01 00:00:00～10-31 23:59:59；事件扫描 10-01～11-30。
- 11月 cohort：11-01 00:00:00～11-30 23:59:59；事件扫描 11-01～12-31。当前数据虽未到12月底，11月底用户第6日已在12月6日结束；不把未来观察期当缺失数据补0。
- 上述日期是本次历史复现参数，下次按任务月份生成并验收，不作为永久默认值。
- 需要顶部第N日去重人数时，另关闭全部商品拆分，只保留日龄；商品人数相加不是全商品去重人数。金额逐日与独立总计对账。
- 本次每个渠道一个新 sheet，横向比较10/11月；三列商品描述 + 两个月各7列人数与7列金额。无付费率。来源没有 product_id 分组，不能伪造或从名称猜ID。

## 留存来源与权限边界

本会话复用 3916（首日R分层）和 4156（新增首日付费留存）的原生报表导出。`nb_open_id` 的跨角色去重与本页5107的 `#user_id` 不是同一主体，不能相互替换。6456 为原生累计付费分析，30日累计定义与回访事件、渠道分组以实际保存配置为准；早期快照“标签至昨日”已经过后续调整，不作为当前规则抄写。

共用的导出、成熟窗及新sheet保护流程见 [原生导出与企微交付](../../global/ta_wecom_exports.md)。阶段交付证据见 [会话归档](../../../projects/auto-project/sessions/2026-12-08-ta-wecom-reuse.md)。
