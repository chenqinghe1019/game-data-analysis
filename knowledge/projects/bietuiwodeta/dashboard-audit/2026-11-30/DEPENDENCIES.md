# 别推我的塔：指标与依赖定义

采集日期：2026-11-30。下面只列本轮直接读到的元数据定义，完整报表快照仍以各报告 JSON 为准。未通过定义页反推未显示的额外限制。

## 公共指标

| 指标 | 当前定义页计算方式 |
|---|---|
| [server_active_roles](source/metrics/server_active_roles.txt) | <br>  - generic "登录登出"<br>  - generic: 的<br>  - generic: 触发角色ID数 |
| [server_cash_arppu](source/metrics/server_cash_arppu.txt) | <br>  - generic "订单完成时"<br>  - generic: 的<br>  - generic: 现金付费金额.总和<br>  - generic: /<br>  - generic "订单完成时"<br>  - generic: 的<br>  - generic: 触发角色ID数 |
| [server_cash_arpu](source/metrics/server_cash_arpu.txt) | <br>  - generic "订单完成时"<br>  - generic: 的<br>  - generic: 现金付费金额.总和<br>  - generic: /<br>  - generic "登录登出"<br>  - generic: 的<br>  - generic: 触发角色ID数 |
| [server_cash_pay_rate](source/metrics/server_cash_pay_rate.txt) | <br>  - generic "订单完成时"<br>  - generic: 的<br>  - generic: 触发角色ID数<br>  - generic: /<br>  - generic "登录登出"<br>  - generic: 的<br>  - generic: 触发角色ID数 |
| [server_cash_paying_roles](source/metrics/server_cash_paying_roles.txt) | <br>  - generic "订单完成时"<br>  - generic: 的<br>  - generic: 触发角色ID数<br>  - emphasis<br>  - generic "现金付费金额": 现金付费金额*<br>  - generic: 有值 |

## 虚拟事件属性

| 名称 | 直接读取的表达式 |
|---|---|
| [#vp@active_days_create](source/properties/active_days_create.txt) | - generic: date_diff('day', date("create_role_time"), date("#event_time")) |
| [#vp@cash_payment_amount](source/properties/cash_payment_amount.txt) | - generic: CASE WHEN "payment_method" = '现金购买' AND try_cast("payment" AS double) > 0 THEN try_cast("payment" AS double) ELSE CAST(NULL AS double) END |
| [#vp@has_cash_paid_by_event](source/properties/has_cash_paid_by_event.txt) | - generic: coalesce(ta_tag."first_cash_pay_time" <= "#event_time", false) |
| [#vp@is_first_pay_day](source/properties/is_first_pay_day.txt) | - generic: date(ta_tag."first_cash_pay_time")=date("#event_time") |
| [#vp@latest_logout_day_age](source/properties/latest_logout_day_age.txt) | - generic: CASE WHEN try_cast(ta_u."latest_online_time" AS double) > 0 THEN date_diff('day', CAST(from_unixtime(CASE WHEN try_cast(ta_u."latest_online_time" AS double) >= 100000000000 THEN try_cast(ta_u."latest_online_time" AS double) / 1000 ELSE try_cast(ta_u."latest_online_time" AS double) END, 'Asia/Shanghai') AS date), CAST(at_timezone(current_timestamp, 'Asia/Shanghai') AS date)) END |
| [#vp@server_open_days](source/properties/server_open_days.txt) | - generic: CASE WHEN "server_open_time" > 0 THEN date_diff('day', date(from_unixtime(CASE WHEN "server_open_time" > 100000000000 THEN "server_open_time" / 1000.0 ELSE "server_open_time" END, 'Asia/Shanghai')), date("#event_time")) + 1 END |
| [#vp@server_open_time_local](source/properties/server_open_time_local.txt) | - generic: CASE WHEN try_cast(ta_u."server_open_time" AS double) > 0 THEN CAST(from_unixtime(CASE WHEN try_cast(ta_u."server_open_time" AS double) >= 100000000000 THEN try_cast(ta_u."server_open_time" AS double) / 1000 ELSE try_cast(ta_u."server_open_time" AS double) END, 'Asia/Shanghai') AS timestamp) END |
| [#vp@total_payment_rmb](source/properties/total_payment_rmb.txt) | - generic: coalesce(ta_tag."total_cash_payment", 0) |

定义页显示的实时可用状态为“不可用”的属性：`#vp@has_cash_paid_by_event`、`#vp@is_first_pay_day`、`#vp@total_payment_rmb`。这是实时模式的元数据状态；页面同时可能显示已连接、数据正常，不能据此判定普通离线查询全部失效。取得表达式不代表已验收执行。

## 标签及解读注意事项

- `rclass_level_role` 是角色ID的SQL标签，显示名“首日付费分层（创角）”，手动更新；界面最后更新2026-11-18 10:24:48，非每日自动更新。
- 当前SQL限定2026-11-16起、正式服release、非空角色、事件日期=事件create_role_time日期，至少有Register；同角色当日现金购买且payment>0的payment求和，按0/6/30/100/300/500/1000分档。金额直接为元。它既不是当前累充，也不是战斗发生时累计现金充值。
- cash_payment_amount只对现金购买且payment>0返回金额；total_payment_rmb则直接取标签total_cash_payment，不能据名称推成事件时累计。has_cash_paid_by_event只比较first_cash_pay_time<=事件时刻。
- 公共server_cash_pay_rate分子的付费人数及server_cash_arppu分母的付费人数在定义页未显示server_cash_paying_roles中“现金付费金额有值”的限制；有效金额求和会排除非现金，但人数公式仍应单独复核。
- latest_logout_day_age相对当前北京时间计算；不能用来回溯历史某日流失。server_open_time_local兼容秒/毫秒，保留原表达式边界判定。

## 尚未展开的依赖

- 本轮未获取完整定义或未在事件属性目录命中的虚拟引用：`#vp@payment_rmb`、`#vp@payment_yuan`
- 未完整展开所有用户属性、维度表、虚拟事件、分群和历史标签SQL；例如历史付费/VIP快照、内充分群及版本生效规则，均不能凭字段名推定。
- 源配置保存了引用名、内嵌指标/过滤及依赖元数据，足够定位，但不等于依赖的当前执行可用性已全部验收。

## 标签证据

- [rclass_level_role-editor.txt](source/tags/rclass_level_role-editor.txt)
- [rclass_level_role-metadata.txt](source/tags/rclass_level_role-metadata.txt)
