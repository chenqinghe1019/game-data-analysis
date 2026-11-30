# 弯月勇者：指标与依赖定义

采集日期：2026-11-30。下面只列本轮直接读到的元数据定义，完整报表快照仍以各报告 JSON 为准。未通过定义页反推未显示的额外限制。

## 公共指标

当前项目44公共指标目录显示“暂无数据”；导出报表仍含 activeusers/payusers/pay_rate/arpu/arppu 的嵌入指标配置。不能据此宣称当前可正常引用，也不能因外层 `analysis=TOTAL_TIMES` 否定其内部 `TRIG_USER_NUM`。

[目录现场](source/metrics-catalog.txt)

## 虚拟事件属性

| 名称 | 直接读取的表达式 |
|---|---|
| [#vp@active_days](source/properties/active_days.txt) | - generic: date_diff('day',date(from_unixtime(ta_u."create_role_time")),date("#event_time")) |
| [#vp@active_days_create](source/properties/active_days_create.txt) | - generic: date_diff('day',date(from_unixtime(ta_u."create_role_time")),date("#event_time")) |
| [#vp@is_first_order](source/properties/is_first_order.txt) | - generic: ta_tag."first_pay_time"="#event_time" |
| [#vp@is_first_pay_day](source/properties/is_first_pay_day.txt) | - generic: date(ta_tag."tag_20260710_1")=date("#event_time") |
| [#vp@openid_create_days](source/properties/openid_create_days.txt) | - generic: date_diff('day',date(ta_tag."open_id_create_time"),date("#event_time")) |
| [#vp@payment_rmb](source/properties/payment_rmb.txt) | - generic: (payment/100) |
| [#vp@payment_yuan](source/properties/payment_yuan.txt) | - generic: "\"payment\"/100" |
| [#vp@server_open_days](source/properties/server_open_days.txt) | - generic: date_diff('day',date(from_unixtime(ta_u."server_open_time")),date("#event_time"))+1 |

定义页显示的实时可用状态为“不可用”的属性：`#vp@is_first_order`、`#vp@is_first_pay_day`、`#vp@openid_create_days`。这是实时模式的元数据状态；页面同时可能显示已连接、数据正常，不能据此判定普通离线查询全部失效。取得表达式不代表已验收执行。

## 标签及解读注意事项

- `rclass_level_role` 显示名“首日付费分层”，分析主体用户，每天01:00更新并保留历史版本。条件窗口2026/01/01至今日：pay_log充值金额（元）求和，活跃天数（事件-创角）=0；按>1000/500/300/100/30/6/0从高向低匹配。免费档窗口内in_out_log次数>0且未先匹配付费档，非全量新增。
- 此标签不是战斗时现金累充；外挂伤害6341独立按pay_log成功现金订单重算累充，不能换成该首日标签。
- 金额属性按payment/100；创角/开服属性包含from_unixtime，不能照抄项目41的时间字段直接date写法。
- is_first_order严格比较first_pay_time与事件时间；is_first_pay_day比较另一标签tag_20260710_1日期，两者语义和依赖均不同。

## 尚未展开的依赖

- 本轮未获取完整定义或未在事件属性目录命中的虚拟引用：`#vp@create_date`、`#vp@create_role_days`、`#vp@server_open_time`
- 未完整展开所有用户属性、维度表、虚拟事件、分群和历史标签SQL；例如历史付费/VIP快照、内充分群及版本生效规则，均不能凭字段名推定。
- 源配置保存了引用名、内嵌指标/过滤及依赖元数据，足够定位，但不等于依赖的当前执行可用性已全部验收。

## 标签证据

- [rclass_level_role-metadata.txt](source/tags/rclass_level_role-metadata.txt)
- [rclass_level_role-rules.json](source/tags/rclass_level_role-rules.json)
