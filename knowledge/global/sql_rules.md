# SQL 统一规范

status: current
effective_date: 2026-10-08
last_verified: 2026-10-08

## 基础
- 方言：TrinoSQL。
- 默认禁用 WITH / CTE。
- 默认禁用 USING，JOIN 使用显式 ON。
- 默认返回最终完整 SQL，不只返回 diff。
- 展示列优先中文别名。
- 金额展示通常保留两位。
- 比例/率默认输出 0~1，不自动乘 100。
- 分母使用 nullif(分母,0) 防止除零。
- D1-D7/D30 等同类指标尽量放一起；人数、金额、率按类型组织。

## 日期与分区
- ${PartDate:date} / ${PartDate:date1} 视为当前作用域中的完整 WHERE 条件。
- 不允许拼成 e.${PartDate:date} 或 "$part_date" ${PartDate:date}。
- 新增日期筛选只圈 cohort；后续事件必须自动延展到目标生命周期窗口。
- 所有事件表扫描尽量保留分区过滤。

## 参数空值
- 文本参数常用于 IS NOT NULL 筛选时，需先处理 NULL 与空字符串。
- 文本缺失统一展示“未获取”。
- 金额类缺失默认 0。
- 无业务含义的缺失数值维度可优先用 -1 哨兵。
- COALESCE 各操作数必须保持可兼容类型，varchar 与 integer 不可直接混用。

## JOIN
- 大事件表先压缩到目标粒度再 JOIN。
- pay_log / in_out_log 等不需要逐事件时先聚合。
- 首次发生日期优先 GROUP BY + MIN。
- 需要“最早时间对应值”时优先 min_by(value,time)。
- 避免两个原始明细表直接 many-to-many JOIN。

## 修改原则
- 有现有 SQL 时做最小必要修改。
- 用户说“这个也改”“按前一个口径”时继承同一 cohort、成熟、分层、JOIN 与输出框架。
- 报错修复先修根因，不顺带改变业务定义。
- 数据全 0、NULL 激增、倍率离谱时优先写核查 SQL，不直接给业务结论。

## 关卡驻留回流与付费归因通用模式（2026-12-08）
- **最后关卡驻留**：若业务定义为“当日推关到某关下线”，按 `(day, "#user_id")` 对当日关卡事件按 `event_time DESC` 取 `ROW_NUMBER() = 1`；若定义为“当日进入本关但未通关”（如 IAA_Game 54_6085），则逐玩家判 `starts > 0 AND passes = 0`，两者不可混用。
- **次日回流成熟窗与筛选隔离**：次日上线表将 `"$part_date"` 前移 1 天后再套用 `${PartDate:date1}` 以自动覆盖 `date1 + 1` 天；次日记录**不得**重复施加“新用户 = 当日注册”等新老筛选；未成熟日期（`DATE_ADD('day', 1, DATE(day)) >= CURRENT_DATE`）回流人数与回流率/流失率输出 `NULL`。
- **付费前最后关卡归因**：有效订单先按用户 + 订单号去重（空单号用时间+商品+金额回退键），再仅对付费用户扫描历史关卡事件，通过 `MAX_BY(level_name, ROW(level_time, level_major, level_minor, level_name))` 取 `level_time <= pay_time` 的最后关卡并按订单粒度 `GROUP BY` 压平，避免多条关卡记录放大付费金额。
- **汇总行关联**：使用 `GROUPING SETS` 同时产出明细与汇总行时，各聚合子表之间对可空维度列使用 `IS NOT DISTINCT FROM` 关联。可复用 SQL 片段生成器见 `scripts/generate_level_retention_pay_sql.py`。
