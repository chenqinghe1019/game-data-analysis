# 萝卜4小游戏：关卡汇总驻留回流与付费指标（37_5662 / 37_6399）

status: current
effective_date: 2026-12-08
last_verified: 2026-12-08

## 身份、入口与保存状态

- 数数项目：`37`（保卫萝卜4小游戏），事件表 `ta.v_event_37`，用户表 `ta.v_user_37`。
- 看板入口：[萝卜4小游戏-关卡分析（37_2024_0）](https://ta-data.feiyu.com/#/panel/panel/37_2024_0)。
- 已原位更新并保存的两份 SQL 报表（保留原 4 个动态参数 `date2` 注册日期、`date1` 数据日期、`selector3` 媒体、`selector4` 新老用户及全部原有列，未新建重复报表）：
  1. `萝卜4小游戏-关卡汇总`（`37_5662`）：[report-37_5662.sql](level-summary-20261208/report-37_5662.sql)
  2. `【按新增天数】萝卜4小游戏-关卡汇总`（`37_6399`）：[report-37_6399.sql](level-summary-20261208/report-37_6399.sql)

## 新增 8 列指标口径

| 分类 | 输出列 | 口径定义 | 格式 |
|---|---|---|---|
| **驻留与次日回流** | `关卡驻留率` | `当日驻留人数 / 本关进入人数`（原 `驻留率` 仍保留为相邻关卡进入人数差 / 当前关卡进入人数） | 4位小数 |
| | `次日回流人数` | 当日驻留用户中，次一自然日有 `ta_mg_show` 上线记录的去重人数；未成熟日期（`DATE_ADD('day', 1, DATE(day)) >= CURRENT_DATE`）输出 `NULL` | 整数 |
| | `次日回流率` | `次日回流人数 / 成熟日期驻留人数` | 4位小数 |
| | `驻留流失率` | `1 - 次日回流率` | 4位小数 |
| **关卡付费** | `付费人数` | 归因到该关卡的有效付费去重人数（无付费为 `0`） | 整数 |
| | `付费率` | `关卡付费人数 / 关卡进入人数`（即关卡付费人数 / 关卡挑战人数） | 4位小数 |
| | `付费金额` | 归因到该关卡的有效订单 `pay_amount` 合计（元，无付费为 `0.00`） | 2位小数 |
| | `付费ARPU` | `关卡付费金额 / 关卡进入人数`（元） | 2位小数 |

## 关键实现规则（可复用模式）

1. **驻留用户判定**：
   - 在当日 4 类关卡事件（`level_start`、`level_dead`、`level_revival`、`level_result`）中，按用户当日最后一条记录（`ROW_NUMBER() OVER (PARTITION BY day, "#user_id" ORDER BY event_time DESC, level_major DESC, level_minor DESC, level_name DESC) = 1`）对应的 `level_id` 确定其驻留关卡。
   - 与 IAA_Game（54_6085）“当日进入本关但未通关”的驻留口径不同，本口径按用户“推关到某个关卡下线”的最后关卡记录判定，不可混用。
2. **次日回流扫描与成熟窗**：
   - 将次日 `ta_mg_show` 的分区日期前移 1 天（`DATE_ADD('day', -1, DATE("$part_date"))`）后再应用 `${PartDate:date1}`，自动覆盖 `date1 + 1` 天。
   - 次日上线记录**不重复施加** `${Selector:selector4}`（新老用户筛选），避免把“当日是新用户、次日已成老用户”的真实回流排除。
   - 仅统计 `DATE_ADD('day', 1, DATE(day)) < CURRENT_DATE` 的成熟日期；未成熟日期回流列输出 `NULL`，避免将不完整次日误判为 0 回流。
3. **付费归因到付费前最后关卡**：
   - 订单取 `order_finish` 且 `TRY_CAST(pay_amount AS double) > 0`（单位为元，不除以 100），先按 `#user_id` + `order_id`（空值构造时间+商品+金额回退键）去重。
   - 仅对有有效订单的付费用户扫描历史关卡事件，通过 `MAX_BY(level_name, ROW(level_time, level_major, level_minor, level_name))` 取 `level_time <= pay_time` 的最后一条关卡记录，并按订单粒度 `GROUP BY` 压平，杜绝关联关卡明细导致金额倍增。
4. **汇总行（GROUPING SETS）一致性**：
   - 驻留、回流与付费均通过 `GROUPING SETS` 与原 `level_agg` 对齐，并以 `IS NOT DISTINCT FROM` 关联；人数统一按 `COUNT(DISTINCT "#user_id")` 去重，保证明细行与 `汇总` 行的比率均在 `[0, 1]` 区间内。
