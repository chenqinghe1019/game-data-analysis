# 下方了：指标与依赖定义

采集日期：2026-11-30。下面只列本轮直接读到的元数据定义，完整报表快照仍以各报告 JSON 为准。未通过定义页反推未显示的额外限制。

## 公共指标

| 指标 | 当前定义页计算方式 |
|---|---|
| [activeusers](source/metrics/activeusers.txt) | <br>  - generic "登录登出"<br>  - generic: 的<br>  - generic: 触发用户数 |
| [arppu](source/metrics/arppu.txt) | <br>  - generic "付费"<br>  - generic: 的<br>  - generic: 付费金额（元）.总和<br>  - generic: /<br>  - generic "付费"<br>  - generic: 的<br>  - generic: 触发用户数<br>  - emphasis<br>  - generic "payment"<br>  - generic: 大于0 |
| [arpu](source/metrics/arpu.txt) | <br>  - generic "付费"<br>  - generic: 的<br>  - generic: 付费金额（元）.总和<br>  - generic: /<br>  - generic "登录登出"<br>  - generic: 的<br>  - generic: 触发用户数 |
| [create_role_cnt](source/metrics/create_role_cnt.txt) | <br>  - generic "登录登出"<br>  - generic: 的<br>  - generic: 触发用户数<br>  - emphasis<br>  - generic "创角时间"<br>  - generic: 相对事件发生时刻在 当天 |
| [pay_rate](source/metrics/pay_rate.txt) | <br>  - generic "付费"<br>  - generic: 的<br>  - generic: 触发用户数<br>  - generic: /<br>  - generic "登录登出"<br>  - generic: 的<br>  - generic: 触发用户数 |
| [payamount](source/metrics/payamount.txt) | <br>  - generic "付费"<br>  - generic: 的<br>  - generic: 付费金额（元）.总和 |
| [payusers](source/metrics/payusers.txt) | <br>  - generic "付费"<br>  - generic: 的<br>  - generic: 触发用户数<br>  - emphasis<br>  - generic "payment"<br>  - generic: 大于0 |

## 虚拟事件属性

| 名称 | 直接读取的表达式 |
|---|---|
| [#vp@active_days](source/properties/active_days.txt) | - generic: date_diff('day',date(ta_u."create_role_time"),date("#event_time")) |
| [#vp@active_days_create](source/properties/active_days_create.txt) | - generic: date_diff('day',date((ta_u."create_role_time")),date("#event_time")) |
| [#vp@create_role_days](source/properties/create_role_days.txt) | - generic: date_diff('day',date(ta_u."create_role_time"),date("#event_time"))+1 |
| [#vp@is_first_pay_day](source/properties/is_first_pay_day.txt) | - generic: date(ta_tag."tag_20260710_1")=date("#event_time") |
| [#vp@openid_create_days](source/properties/openid_create_days.txt) | - generic: date_diff('day',date(ta_tag."open_id_create_time"),date("#event_time")) |
| [#vp@payment_rmb](source/properties/payment_rmb.txt) | - generic: ("payment"/100) |
| [#vp@payment_yuan](source/properties/payment_yuan.txt) | - generic: "\"payment\"/100" |
| [#vp@server_open_days](source/properties/server_open_days.txt) | - generic: date_diff('day',date(ta_u."server_open_time"),date("#event_time"))+1 |

定义页显示的实时可用状态为“不可用”的属性：`#vp@is_first_pay_day`、`#vp@openid_create_days`。这是实时模式的元数据状态；页面同时可能显示已连接、数据正常，不能据此判定普通离线查询全部失效。取得表达式不代表已验收执行。

## 标签及解读注意事项

- `rclass_level_role` 显示名“首日付费分层（创角）”，分析主体“用户”，并非当前累计充值。每日00:00更新，保留历史版本。按先高后低的条件优先匹配；窗口2025/12/01至今日，付费金额（元）总和与事件创角日龄=0共同约束付费档，阈值>1000/500/300/100/30/6/0。免费档是窗口内做过登录登出次数>0且未先匹配付费档，不能称所有注册用户。
- 金额两个属性 payment_yuan 与 payment_rmb 均按payment/100；不代表每张自写SQL均已换算或排除代币。
- active_days_create/active_days为创角日龄0起算；create_role_days为1起算；openid_create_days依赖openid首次创建标签，不能混用。
- 公共指标pay_rate当前显示付费触发用户数/登录登出触发用户数，未显示payusers中payment>0条件；ARPPU分母显示该条件。不要仅凭公共指标名认为筛选完全一致。

## 尚未展开的依赖

- 本轮未获取完整定义或未在事件属性目录命中的虚拟引用：`#vp@ali_test_user`、`#vp@payment_all_exclude_coupon`、`#vp@product_id_name@price`、`#vp@product_id_name@product_type_one`、`#vp@product_id_name@product_type_two`、`#vp@vip_level_text`
- 未完整展开所有用户属性、维度表、虚拟事件、分群和历史标签SQL；例如历史付费/VIP快照、内充分群及版本生效规则，均不能凭字段名推定。
- 源配置保存了引用名、内嵌指标/过滤及依赖元数据，足够定位，但不等于依赖的当前执行可用性已全部验收。

## 标签证据

- [rclass_level_role-metadata.txt](source/tags/rclass_level_role-metadata.txt)
- [rclass_level_role-rules.json](source/tags/rclass_level_role-rules.json)
