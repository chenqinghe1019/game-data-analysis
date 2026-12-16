# SQL 统一规范

status: current
effective_date: 2026-10-08
last_verified: 2026-12-16

## 基础
- 方言：TrinoSQL。
- 默认禁用 WITH / CTE。
- 默认禁用 USING，JOIN 使用显式 ON。
- 默认返回最终完整 SQL，不只返回 diff。
- 展示列优先中文别名。
- 金额展示通常保留两位。
- 比例/率默认输出 0~1，不自动乘 100，按 [2026-12-10 项目工作规范](../../PROJECT_WORKING_RULES.md)保留四位小数，TrinoSQL 默认使用 `ROUND(分子 * 1.0000 / NULLIF(分母, 0), 4)`；除非用户另有要求，不使用 `* 1.0`。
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

## 跨项目主线关卡核心指标对比与输出习惯（2026-12-09）
- **完整 SQL 落地文件**：每次输出或修改完整 SQL 时，默认将最终完整版写入 `output/` 下的 `.sql` 文件并给出可点击链接，方便直接打开全选复制；较长 SQL 无需在聊天窗重复贴整段代码（除非明确要求）。
- **核心关卡指标精简**：聚焦主线通关表现时，默认仅输出 `挑战人数、挑战次数、首通率、人数通关率、次数通关率（含跳关）、平均通关时长（剔除跳关）` 6 项核心指标，不展开冗余过程列（如正常通关人数/次数、失败次数、无结算次数等）。
- **跳关统一口径**：步步 `battle_result = 2` 判为跳关；下方了 `battle_result = 2` 或 `(battle_result = 1 AND duration = 0)` 判为跳关。首通率、人数通关率、次数通关率均计入跳关；平均通关时长严格剔除跳关且仅统计 `battle_duration > 0` 的有效场次。
- **跨项目关卡对齐**：不同项目主线关卡 ID 编码不同（如下方了为线性 `1~N`，步步为章节编码 `102, 103, 201...` 且排除 `<= 101`）时，对比分析按各项目关卡升序生成 `关卡序号 (1, 2, 3...)` 对齐，并同时保留两侧原始 `主线关卡ID`。[可复用 SQL](../../sql/bubu_xiafangle_stage_core_metrics.sql) 输出两个项目各自的原始关卡 ID，关卡序号需在对比整理时另生成。每个项目使用同一份固定关卡映射贯穿所有生命周期日和付费档，避免样本缺关导致序号错位。项目 22 的事件、创角转换与金额规则见[步步 FACTS](../projects/bubu/FACTS.md)。

## 阵容留存、流失明细与开服进度时长习惯（2026-12-09）
- **动态累计付费分层与性能优化**：按新增第 N 天或开服第 N 天做动态累计付费分层时，`pay_log` 必须先按 `(account_id, pay_day)` 聚合为 `pay_daily` 再与目标粒度 LEFT JOIN，避免大表流水明细直接关联导致膨胀与超时；事件表统一计算 `event_bounds` 做字符串分区裁剪（`"$part_date" BETWEEN min_date AND max_date`）。
- **单次扫描配对战斗时长与胜负**：统计主线挑战时长与胜负结果时，单次扫描 `battle_star` 与 `battle_result`，按 `(account_id, battle_uid)` 聚合 `start_time`、`end_time`、`map_id`、`battle_result`，单局有效时长取 `DATE_DIFF('second', start_time, end_time) BETWEEN 0 AND 1800`。
- **英雄星级回溯口径**：需要还原玩家在某时间点/某天上阵英雄的真实星级时，基于 `role_obtain_log`（初始星级）、`role_upstar_log`、`role_back_star_log`（`nstar`）与 `role_lost_log`（持有状态 `is_owned=0`）按实例 `ins_id` 取截至目标时间点的最新状态，再按英雄取持有实例最高星级。

## 合服与生命周期曲线 SQL 习惯（2026-12-09）
- **节点列数值化**：按 `D1、D7、D15、D30、D45...` 展开生命周期曲线时，`节点` 列直接输出数值（`1, 7, 15, 30, 45...`），不拼 `'D'` 前缀，便于排序、透视与画图。
- **精简上期冗余列**：当结果表已按 `节点` 纵向展开完整曲线时，不重复输出 `上一节点`、`上期LTV`、`上期留存` 等冗余列；仅保留当前节点值与 `LTV增长倍率` / `留存变化倍率`（纯数值保留 4 位小数，不混入文本标记，避免破坏排序与图表）。
- **合服区间不加权标记**：按区服批次分组看 S2/S3 合服影响时，不用“加权平均合服天数”只标单个 15 天窗口（会掩盖跨区间的受影响区服）；应保留 `S2/S3合服天数范围`（如 `D88~D101`），并对**所有包含合服区服的 15 天节点**均打上 `S2合服区间` / `S3合服区间` / `S2&S3合服区间` 标记。
- **剩余活跃付费人数口径**：节点当天有 `in_out_log` 登录，且截至当天（含当天）历史累计有过 `pay_log`（`payment > 0`）的去重人数。
- **未到来节点活跃为 0 的口径**：为展示未成熟累计 LTV 将最大观察节点向上取整到 15 的倍数（`CEIL(已开服天数 / 15.0) * 15`）时，尚未到达的终点当天留存与剩余活跃付费人数为 `0` 属正常现象，解读时结合 `成熟情况` 区分。可复用 SQL 见 `sql/xiafangle_s2_s3_merge_ltv_retention.sql`。

## 流失与分段回流 SQL 通用模式（2026-12-15）
- **固定流失资格窗，避免终生累计流失接近 100% 不可比**：按首次登录周/日统计流失与回流时，若按“全历史任意时刻连续 7 天未登录”定义流失，数学上等价于 `1 - 长期留存率`，老周必然接近 `98%~99.9%` 且不同周龄不可横向对比；应按业务约定锁定固定流失窗口（如“新增 D1~D30 内流失”，`login_date <= date_add('day', 29, first_login_date)`）作为统一分母。
- **区分“流失后 N 天内回流”与“断登满 N 天后回流”**：若业务要看 30~59 日 / 60 日以上回流，须直接按相邻登录间隔 `date_diff('day', login_date, next_login_date)` 分段（`BETWEEN 30 AND 59` / `>= 60`），避免把仅断登 8~29 天就回归的玩家误算为 30 日回流；在 D1~D30 窗口内，同一玩家至多只能触发一次 `>= 30` 天断登（因 `D1 + 30 = D31 > D30`），用同分区窗口 `min(login_date) OVER (PARTITION BY 玩家)` 与 `lead(login_date)` 即可保证三类状态互斥且严格加总。
- **整周成熟门槛**：按自然周（`date_trunc('week', first_login_date)`）汇总时，必须以该周最后一天（`week_start + 6`）叠加目标窗口判断整周成熟（例如 D30 + 7 天流失确认用 `week_start + 42 <= 昨日`，D30 + 59 天回流成熟用 `week_start + 94 <= 昨日`），未成熟周对应列输出 `NULL`，防止末尾半截周出现 `11.9%` / `0%` 的假低值。
- **单次扫描多口径对照核查**：当流失/留存比例疑似异常时，可在同一次事件表扫描中按事件/字段打标，并用 `min(CASE WHEN 标记 = 1 THEN login_date END) OVER (PARTITION BY 玩家 ORDER BY login_date ASC ROWS BETWEEN 1 FOLLOWING AND UNBOUNDED FOLLOWING)` 求各口径的下一登录日，一次查询同时对比数据源漏报与口径差异。参考模板：`sql/check_xiafangle_7d_churn_anomaly_v41.sql`。

## 英雄星级分位、排期阶梯贡献与跨项目纯现金对标模式（2026-12-15）
- **英雄窗口最高星级与 VIP 原值分位（`APPROX_PERCENTILE`）**：基于 `role_obtain_log` / `role_upstar_log` / `role_back_star_log` / `role_lost_log` 按实例 `ins_id` 还原窗口前保有状态（`MAX_BY(...) FILTER (WHERE event_time < window_start)`）与窗口内最高星级，匹配英雄维表时同时兼容 `heroname` 与数字 `heroid`，按原值 VIP（`V0~Vn` + `GROUPING SETS` 汇总行）同步输出拥有率、满星率及已拥有/全活跃 `P25/P50/P75/P90/P95`。参考模板：`sql/xiafangle_hero_window_star_percentile_by_vip_v41.sql`。
- **排期活动分阶段阶梯倍率贡献**：在单次 `pay_log` 扫描中同时汇总各前置节点累计盘子（如 `D5/D14/D21/D30`）与各付费小类分阶段消费（`D6~14/D15~21/D22~30/D31~60`），用 `本段小类金额 / 上节点累计盘子` 计算单活动阶梯贡献，保证同一节点内全部小类之和严格等于本段总阶梯增量。参考模板：`sql/xiafangle_schedule_event_stage_ltv_contrib_v41.sql`。
- **跨项目纯现金 LTV 阶梯对标**：含代币消费项目（如下方了 v41）与无代币映射项目（如一步两步 v22）对标时，统一用 `payment > 0` 纯现金口径，分别取满 `D30` 与满 `D60` 成熟样本，同时输出 LTV 绝对值与累计倍率，并在表头注明各自分析主体。参考模板：`sql/xiafangle_vs_bubu_ltv_ladder_d1_d60_cash_v41_v22.sql`、`sql/bubu_vs_xiafangle_mid_high_r_d1_d30_cash_v41_v22.sql`。

## 跨项目双边含券消费对标、全量排漏与同秒发奖反查模式（2026-12-16）
- **跨项目双边对称含券消费 SQL**：在商品/模块粒度对比步步（v22）与下方了（v41）真实消费时，步步剔除 `product_type = 'PayStoreVoucher'` 购买，并用 `product_id` 同期历史现金单价中位数（`APPROX_PERCENTILE`）+ 唯一单价 `product_name`（`MIN = MAX`）兜底还原 `change_reason = 5` 金券消耗；下方了剔除 `代金券` 购买并取现金优先/`token_payment` 消费。单条 SQL 内通过 `GROUPING SETS` 同时输出大盘 LTV、模块汇总与单品明细，避免拆表漂移。参考模板：`sql/bubu_vs_xiafangle_d1_d30_push_pack_ex_hero_inc_tomb_v22_v41.sql`。
- **白名单/类目补集排漏核查**：完成模块或白名单分析后，应对未入选的全部同类候选（如 v22 其余 `PayStorePopUp`、v41 其余 `事件礼包` 与 `UNMAPPED` 项）跑一次补集分组汇总，确认零漏算与边界归属。
- **礼包实发内容同秒反查法**：当原配置表不在本地但需核实某商品到底发放什么道具时，可取历史 `pay_log` 样本单，按同一 `#account_id` 关联 `ABS(DATE_DIFF('second', p."#event_time", g."#event_time")) <= 2` 的 `item_log` / `money_log`，取 `dt_sec = 0` 精确还原道具 ID、名称与数量。
