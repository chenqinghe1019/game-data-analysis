# 步步 Canonical Facts

status: current
effective_date: 2026-10-08
last_verified: 2026-12-22

## 基础
- 项目：步步 / 一步两步
- 用户表：ta.v_user_22
- 事件表：ta.v_event_22（赛季字段为 `season_id`，double；用户表当前赛季为 `season`）
- 表后缀：22
- 活跃事件：log_in_out
- 英雄映射表：[bubu_hero_mapping.csv](heroes/bubu_hero_mapping.csv)（含英雄ID、英雄名称、属性、品质、品质名、卡分类，2026-12-16 用户提供）；`battle_log.hero_id` 为 `double`（字符串化带 `.0`），关联映射前需做 `DOUBLE -> BIGINT -> VARCHAR` 去 `.0`。
- 赛季前中后期英雄上阵率排行 SQL：[season_stage_last_day_hero_usage_rank_v22_20261216.sql](../../../sql/bubu/season_stage_last_day_hero_usage_rank_v22_20261216.sql)（按区服×赛季活跃天数三等分取各阶段最后一天，全 `battle_type`，去重上阵人数 / 当天有战斗上阵记录总人数）。
- 旧 v21/v2 口径不作为当前默认。

## 推送礼包与代金券消耗口径（2026-12-16 线上核验）
- **配置表归档**：全量商店配置见 [bubu_all_gifts.csv](../../../游戏项目/步步/配置/礼包/bubu_all_gifts.csv)（1,547 条），推送专项配置见 [bubu_popup_gifts.csv](../../../游戏项目/步步/配置/礼包/bubu_popup_gifts.csv)（`StoreType = PopUp`，216 条）；另储备 4 个在 24.11 期未产流水的 `PopUp` 系列（`钜惠替身卡包`、`活动限时推送`、`治疗/训练触发礼包`）。
- **原始事件类型与结构**：`ta.v_event_22` 的 `pay_log` 中推送礼包原始 `product_type` 为 **`PayStorePopUp`**（非中文 `'推送'`）；24.11 期线上 `PayStorePopUp` 全部落在 12 大在售系列（`冒险/海岛终身限购` 5 阶、`冰川礼包 1~9` 及 9 条「6 阶×3 槽动态滑窗」18 SKU 资源补给线）。
- **金券/代金券实际消费口径**：`v_event_22` `pay_log` 同时存在购买金券（`product_type = 'PayStoreVoucher'`，`payment > 0`）与金券消耗（`change_reason = 5` 且 `payment = 0`）两类记录；计算商品级实际消费（跨项目双边含券对标）时须**剔除 `product_type = 'PayStoreVoucher'`** 避免重复计价，现金直购取 `payment / 100`，`change_reason = 5` 消耗单优先按 `product_id` 关联同期正式服历史现金单价中位数（`APPROX_PERCENTILE(payment / 100.0, 0.5)`），未命中时仅对历史单价唯一（`MIN = MAX`）的 `product_name` 兜底，避免同名多档串价。
- **跨项目推送礼包可复用 SQL**：[bubu_vs_xiafangle_d1_d30_push_pack_ex_hero_inc_tomb_v22_v41.sql](../../../sql/bubu_vs_xiafangle_d1_d30_push_pack_ex_hero_inc_tomb_v22_v41.sql)（数数已存报表 `41_6570`）。
- **报表 `41_6570` 的复用边界（2026-12-17 源码核对）**：步步 v22 分支以 20 个精确礼包名或原始 `product_type` 含「推送」归类。原始类型为 `PayStorePopUp` 且未命中名单的记录不会计入推送子项。换期或新增礼包时，先用同期 `PayStorePopUp` 实购记录核对名单覆盖，再复用推送子项结果。两项目的分子和分母均只纳入已满 D30 的正式服角色，D1 为创角自然日，D30 为创角日加 29 天，且 D30 最晚为查询日的前一天。

## 主线关卡与下方了对比（2026-12-09）

- 来源：ChatGPT「生成SQL查询」中用户提供的步步实际 SQL（北京时间 15:25），并与仓库现有[两项目关卡核心指标 SQL](../../../sql/bubu_xiafangle_stage_core_metrics.sql)及 [v22 SQL 口径](../../../sql/bubu_v22_sql_notes.md)核对。
- 本报表用正式服角色 `#account_id`，创角时间由 `FROM_UNIXTIME(create_role_time)` 转换。主线开始事件 `battle_log`、结算 `battle_result`，`CAST(battle_type AS varchar) IN ('1','BattleSection')`，关卡 `map_id > 101`。比较时保留原始章节编码。
- 日龄：用户参考 SQL 的 `active_days` 创角日为 0；对比 SQL 用 `DATE_DIFF('day', create_date, event_date) + 1` 输出新增第 N 天（D1 为创角日）。按角色、生命周期日计算 `pay_log.payment / 100`（分转元）后累计分层，历史用户属性 `total_payment` 已是元，沿用其独立口径。
- 此对比 SQL 将结算结果 1 归为正常通关、2 归为跳关。通关率含跳关，正常通关时长取有效正值 `battle_time`。下方了使用不同开始事件及跳关条件，详见[跨项目 SQL 规则](../../global/sql_rules.md)。以上开始事件、主线筛选与日龄来自用户 SQL；归档对比 SQL 已静态核对，未重新执行线上查询。

## 新增前三日成长分布（2026-12-14）

- 适用一步两步（项目 22）2026 年 6–7 月新增正式服角色。按 `#account_id` 取最早创角时间，创角自然日为 D1。D1–D3 只用于取成长指标，D7 留存和 D3–D7 推关用于筛选同一 cohort。
- 同时满足三项条件：D1–D3 在主线通关 1-3（`map_id=103`），D7 当天有 `log_in_out`，D3–D7 首次通关至少 4 个不同主线关卡。以角色×关卡在 D1–D7 的首次通关日判定，D3、D7 均含，D3 首通 1-3 也可计入四关。主线类型为 `1` 或 `BattleSection`，通关纳入结果 1 与 2。
- D1–D3 每角色取一值：[主线最高通关关卡](../../../sql/bubu/d1_d3_retained_growth_mainline_v22_20261214.sql)、[最近一次可解析战力](../../../sql/bubu/d1_d3_retained_growth_power_v22_20261214.sql)（`log_in_out` 或 `battle_log`）、[最近一次有等级数据的主线阵容平均等级](../../../sql/bubu/d1_d3_retained_growth_hero_level_v22_20261214.sql)（`battle_log.heroobject`），以及[海岛最高挑战关卡](../../../sql/bubu/d1_d3_retained_growth_island_v22_20261214.sql)（`battle_log`、`battle_type=2`）。四项分母均为符合入组条件的角色，缺失值保留为独立分组，战力和英雄等级按归档 SQL 中的固定区间统计。
- 来源：2026-12-14 ChatGPT「查询关卡类型枚举」用户确认及四份可读最终版 SQL。已静态核对查询、日期和共同分母，尚无独立数数执行记录。本专题的人群条件适用于这四项分布。

## 活动日期
厨神小当家：
- 授权：2025-05-16~2025-07-15
- 第一期：2025-05-24~2025-06-02
- 第二期：2025-06-21~2025-06-30

保卫萝卜：
- 授权：2025-07-31~2025-10-31
- 第一期：2025-08-07~2025-08-16
- 第二期：2025-09-22~2025-09-27
- 第三期：2025-09-29~2025-10-08

葫芦兄弟：
- 授权：2026-01-26~2026-03-31
- 第一期：2026-02-02~2026-02-11
- 第二期：2026-03-20~2026-03-29

我叫MT：
- 授权：2026-05-10~2026-08-31
- 第一期：2026-05-23~2026-06-01
- 第二期：2026-06-20~2026-06-29
- 第三期：2026-07-25~2026-08-03

汪东城代言人：2026-07-30~2026-08-12。
月度活动：2026-07-30~2026-08-12。

联动双战令：
- 厨神 2025-06-14~2025-06-20
- 萝卜 2025-09-12~2025-09-18
- 葫芦 2026-03-16~2026-03-22
- MT 2026-07-06~2026-07-11
- 商品 30012/30013/30014

## 开服条件
- 除月度活动外默认开服天数 >=7。
- 月度活动、汪东城：开服天数 >0。

## 活动支付
- 渠道限制：channel_id=2（微端/微信）。
- temp_use1_22.price 用于活动付费金额。
- 活动付费人数：price>0。
- 月度活动 905/906 同时计入“汪东城活动”和“月度活动”。

## 美团专题
- 渠道：3048813。
- 纯新后续 N 日付费及付费留存。
- 纯新前七日注册留存。
- 服务器维度后续 N 日付费及付费留存。
- 5/6/7/8月新增周维度分R付费留存。
- 生命周期输出天数使用 1、2、3…，不带 D，便于排序。

## 支付宝渠道口径与埋点提示（2026-12-22）
- 支付宝事件渠道筛选：`ta.v_event_22."channel_id"`，统一用 `REGEXP_REPLACE(TRIM(CAST(e."channel_id" AS VARCHAR)), '\.0$', '') = '100'`；上线观察起点为 `2024-12-27`。
- 支付宝渠道下 `ta_mg_show`、`ta_app_start`、`create_role` 无上报，活跃事件使用 `log_in_out`。
- `active_log.node_name` 引导节点（`EndLoading` / `Login` / `Register` / `BeginGuideMap` / `EndGuideMap` / `EnterHome`）中，`EndLoading` 与 `Register` 的 `#account_id` 上报不全（`EndLoading` 为 0、`Register` 仅少量），统计引导转化漏斗时必须按 **`#distinct_id`** 去重。
