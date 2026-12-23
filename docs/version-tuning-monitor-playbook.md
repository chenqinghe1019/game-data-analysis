# 《下方了》版本调优监控全流程复盘与技能手册

> 生成时间：2026-12-23 ｜ 适用项目：《下方了》（ThinkingData 项目 `41`）｜ 对应版本节点：`2026-12-21` 更新  
> 目的：沉淀本次对话跑通的 **端到端标准流程、硬性口径护栏、可复用提示词、核心知识点与工具技能**，供后续任意版本调优周期直接套用。

---

## 一、全流程 6 阶段 SOP

```mermaid
flowchart LR
    S1["1. 口径对齐与拆解"] --> S2["2. 数数建模与看板搭建"]
    S2 --> S3["3. 看板页规范导出 CSV"]
    S3 --> S4["4. 单 Sheet 汇总表 + 2x 截图"]
    S4 --> S5["5. 企微在线表原地替换"]
    S5 --> S6["6. 人工确认后群聊推送"]
```

| 阶段 | 核心动作 | 关键验收标准 |
| :--- | :--- | :--- |
| **1. 口径对齐与拆解** | 明确更新项、目标付费小类、核心衡量指标（统一导向 **LTV 倍率与留存**）、切分日 `cutoff` | 不看绝对人数、不看老服横截面、不写“正向/提升”等主观词 |
| **2. 数数建模与看板搭建** | 建独立空间 `版本调整优化监控`（3 个看板：核心评估 / 养成线参与度 / 功能调整细项）；SQL 统一纯开服队列 + 完整自然日；图表统一 `一维表 + 大图 + 2 位百分数 + 图内筛选器` | 每张报表保存后执行 `page.reload()`，确认无 `_temp`、枚举与格式持久化 |
| **3. 看板页规范导出 CSV** | **仅在 `#/panel/panel/...` 看板页面**刷新并导出 CSV（严禁进 `#/tga/ide/...` 导出），避免 `_temp` 或丢筛选器 | 文件头与行数核对无 `盘中*`、无 `跨版过渡` |
| **4. 单 Sheet 汇总表 + 2x 截图** | 运行 `build_1221_report.py` 生成 `A:J` 10 列单 Sheet Excel（含绿升红降变化公式列），再通过 `render_wecom_images.py` 用无头 Chrome 2x Retina 渲染图 1 / 图 2 | 自动审计 `0` 公式错误/禁用词；**必须用 `read_file` 目视检查两张 PNG 无截断** |
| **5. 企微在线表原地替换** | 通过 `wecom-cli.exe sheet import --append-doc-id` 追加新子表 → 校验数据 → 删除旧子表 → 重命名为 `12.21更新效果分析` | 严禁新建重复文档；最终 `sheet get` 确认仅保留 `1` 个子表，公式计算值正确 |
| **6. 人工确认后群聊推送** | 用户明确批准后，通过 `wecom-cli.exe message aibot send` 推送 **Markdown 精简速报（含企微表链接 + 3 个数数看板链接）+ 图 1 + 图 2** | 3 条消息均返回 `success: True`；默认保持不推送状态（“先不要推送”） |

---

## 二、核心关键记忆点与硬性护栏（必守）

### 1. 分析原则（踩坑沉淀）
- **终极目标只看 LTV 倍率与留存**：不看活跃老玩家，不看付费人数绝对值，不看 `1B` 的 `ARPU` 变化。
- **纯开服队列闭环（严禁跨版老服混入）**：
  - `1_调整前`：`ev_date < cutoff_dt`（纯旧版）；
  - `2_调整后`：`open_date >= cutoff_dt`（纯新服；严格剔除 `open_date < cutoff_dt AND ev_date >= cutoff_dt` 的跨版过渡老服，避免把老服的 D7 当成新服 D7）。
- **只展示已完结完整自然日（去掉 `盘中*` 三阶段）**：
  - 条件：`ev_date < current_date` 且 `cutoff_dt + (open_day - 1) < current_date`；
  - 对比阶段仅保留 **`1_调整前`** 与 **`2_调整后`**，未满天数的节点留空（如截至 `12-23` 纯新服仅出 `D1 / D2`，后续自动长出 `D3/D5/D7`）。
- **留存防早盘稀释**：次日留存严格限定 `ta.ev_date <= current_date - 2`。
- **表现与结论分离**：禁止在表格内塞“显著提升 / 正向 / 达标 / 待观察 / 异常核查”等标签；统一用 **`前 / 后 / 变化`** 并对变化列做 **绿升红降**。
- **表格清爽规范**：单 Sheet、固定 `10` 列 `A:J`、1 行 = 1 指标/维度、1 格 = 1 纯数字、删掉无明显问题的冗余明细表（如本次已删 `2C`）。

### 2. 业务效果评估方法（三层漏斗）
1. **投放 / 体验是否落地**（例：高抽人均领签、白娘子上阵对局大招成型率）。
2. **对应付费小类增量倍率是否拉升**（例：`新人特惠`、`进阶签到(白娘子)`、`神器全线`、`豪华签到`）。
3. **留存与大盘累计 LTV 倍率是否抬升**（**只有同时拉动付费或留存才算正向**；重点防早期投放透支中后期付费）。
- **复盘节奏**：`D3` 完结看早期放量与神器首次表现 → `D5` 看是否透支中段卡池 → `D7` 完结用 `41_6572` / `41_6631` 正式结案。

---

## 三、核心知识点与字段踩坑清单（《下方了》v41）

> 完整权威版同步维护在 [field_pitfalls.md](file:///c:/Users/feiyu/Downloads/%E5%80%8D%E7%89%B9/knowledge/global/field_pitfalls.md)

| 模块 | 关键字段 / 口径 | 常见大坑 |
| :--- | :--- | :--- |
| **基础过滤** | 正式服 `domain = 'release'`，角色 `#user_id`，剔除内充群 `cohort_20260705_114557` | `payment / 100.0`（分→元），代币兜底 `token_payment / 100.0` |
| **有效消费口径** | 剔除 `product_type_two = '代金券'`；剔除 `product_type = '直充'` 中非钻石直充 | 买代金券不计入商品消费 |
| **神器星级还原** | `role_art_upstar_log`：`cast(try_cast(ostar AS double) AS int) + 1`；合并 `role_art_back_star_log`（`-1`），按 `(#user_id, ins_id)` 取 `max_by(state_star, "#event_time")` | `nstar` 有埋点 Bug（实记等级非星级）；**12.21 仅将 10★/20★ 所需星石降为原 5★/15★ 数值，实际达标门槛仍是 `≥10★ / ≥20★ / ≥30★`，绝不能用 `≥5★`** |
| **神器星辰石消耗** | `item_log` 中 `item_id IN (1000105, 1000106)`：**`change_reason = 791`（升星消耗） − `change_reason = 793`（重置星级返还）** | 只算 `791` 会把反复重置重洗重复计数（如 `D2 V7+` 调整前虚高 `24.72` 颗） |
| **神器动态 VIP** | `vip_change_log` 取截至观察日最高等级，分 `V0(<6元) / V1-V3(6-200) / V4-V6(200-2k) / V7+(>=2k)` | 首日高进度付费玩家就会解锁神器，不能只从 D3 开始看 |
| **1-3 后首充转化率** | 分母 = 截至当日累计通关主线 1-3（`battle_result`, `battle_type=1`, `map_id>=3`, `battle_result IN (1.0, 2.0)`）；`6元首充` = `product_type_two='新人特惠' AND (product_name='新人特惠6元' OR product_id=1)` | 含折后 `3` 元实付订单；不能用付费人数绝对值对比 |
| **高抽投放** | `item_log` `item_id = 1000006`（高级灵签，`change_type = 1`）：`14345` 在线奖励、`4098` 七日成就、`4097` 七日任务、`14401` 新人特惠 | `14401` 人均领签降低可能只是低档 `item_num=5` 领奖人数暴增稀释，要结合发放笔数核查 |
| **白娘子大招** | 先在 `battle_star`（`battle_type=1`）看 `roleid=1020` **上阵率**，再以上阵对局为分母关联 `rougue_skill`（`skill_chosen` 前 5 位 `10203`）看**大招成型率** | 不能用全体活跃直接看渗透率 |
| **原因维表拼写** | `ta_ext.change_reason_41` 主键列名是 **`change_reson`**（少字母 `a`） | 别写成 `change_reason` 报错 |
| **数数百分比与筛选** | SQL 比率统一用 **`ROUND(num * 1e0 / NULLIF(den, 0), 4)`** 输出 `0~1` 四位小数 → 在 `一维表` 设 **`2 位百分数`** 并配 **`图内筛选器`** | 禁止 `BIGINT * 1.0 / BIGINT` 截断精度；禁止难懂的多线单轴折线图 |

---

## 四、可复用提示词模板（下次直接复制）

### 模板 1：新版本调优看板搭建 / 更新
```text
基于《下方了》（项目 41）{日期} 更新内容，沿用版本调优监控标准更新看板空间（41_2348 / 41_2344 / 41_2345）：
1. 严格使用纯开服队列（ev_date < cutoff_dt vs open_date >= cutoff_dt，剔除跨版过渡老服）且仅统计已完结完整自然日（ev_date < current_date，不加盘中*）。
2. 对比阶段仅保留 1_调整前 / 2_调整后；比率统一 * 1e0 输出 0~1 四位小数，图表使用 一维表 + 大图 + 2 位百分数 + 图内筛选器。
3. 本次具体调整项为：{逐条列出调整项与对应道具/change_reason/付费小类}。
4. 完成后逐张保存并 page.reload() 验证无 _temp。
```

### 模板 2：产出单 Sheet 效果分析表与企微在线表更新
```text
严格从 3 个看板页面（#/panel/panel/...，禁止进 #/tga/ide/...）刷新并导出最新完整自然日 CSV。
沿用 10 列 A:J 单 Sheet 结构更新本地 Excel、2x Retina 预览图（图1/图2）及原企微在线表格（docid: e3_AHIAXniAAIQCNdbjKsl3wSY2r4We1_a，原地追加新子表后删除旧子表，不新建重复文档）：
- 全部对比表统一使用 前 / 后 / 变化（公式列，绿升红降），不放 ARPU 变化、不放主观标签、不放冗余明细表。
- 先目视检查 PNG，暂时不要推送群聊，等我确认。
```

### 模板 3：整合推送群聊
```text
将最新纯开服队列完整日速报（精简结论 + 分项关键数据 + 复盘节点 + 企微在线表格链接 + 3 个数数看板直达链接）与图1、图2一并推送至群【下方了】版本调优数据效果监测。
```

---

## 五、资产与工具技能索引

### 1. 数数科技在线资产（项目 41）
- **看板 1（核心评估）**：[41_2348](https://ta-data.feiyu.com/#/panel/panel/41_2348)（含 `41_6631` 开服日 LTV、`41_6632` 付费小类对比）
- **看板 2（养成线参与度监控）**：[41_2344](https://ta-data.feiyu.com/#/panel/panel/41_2344)（含 `41_6621` 动态 VIP 神器、`41_6622` ≥10★ 分层）
- **看板 3（功能调整细项监控）**：[41_2345](https://ta-data.feiyu.com/#/panel/panel/41_2345)（含 `41_6624` 白娘子、`41_6625` 1-3 后首充与高抽、`41_6626` 同对齐窗 128+ 与签到）
- **长端 LTV D1~D7 连续累计倍率报表**：`41_6572`（按天×付费小类）、`41_6574`（按天×付费项）

### 2. 本地 SQL 与交付文件
- 核心小类：`output/xiafangle_core_subcat_compare_side_by_side_v41.sql`（`41_6632`）
- 神器动态 VIP（含净耗星石 `791-793`）：`output/xiafangle_growth_artifact_open_day_v41.sql`（`41_6621`）
- 神器 ≥10★ 分层：`output/xiafangle_growth_artifact_hero_tier_ret_v41.sql`（`41_6622`）
- 白娘子与进阶签到：`output/xiafangle_feature_bainiangzi_v41.sql`（`41_6624`）
- 1-3 后首充与高抽：`output/xiafangle_feature_high_gacha_supply_v41.sql`（`41_6625`）
- 同对齐窗 128+ 与签到：`output/xiafangle_feature_pack_tiers_v41.sql`（`41_6626`）
- 按天×付费小类 LTV 倍率：`output/xiafangle_daily_pay_subcat_ltv_mult_monitor_v41.sql`（`41_6572`）
- 交付 Excel：`output/下方了_1221更新效果分析表_20261223.xlsx`
- 预览图：`output/下方了_1221更新效果分析表_图1_大盘与核心结论.png`、`output/下方了_1221更新效果分析表_图2_明细与专题.png`
- 生成脚本（会话 scratch 目录）：`build_1221_report.py`、`render_wecom_images.py`

### 3. 企微资产与 CLI 技能
- **原在线表格**（`docid = e3_AHIAXniAAIQCNdbjKsl3wSY2r4We1_a`）：[《下方了》12.21更新效果分析表（2026-12-23）](https://doc.weixin.qq.com/sheet/e3_AHIAXniAAIQCNdbjKsl3wSY2r4We1_a?scode=AAcAGwdDAA8CE2x0kMAHIAXniAAIQ)
- **目标群聊**：`【下方了】版本调优数据效果监测`（`chat_id = wrBxtDDwAAPoRMkmCS3KamMu904LZ99A`）
- **本机 `wecom-cli.exe`**：`%LOCALAPPDATA%\GravityWeComReport\wecom-cli\node_modules\@wecom\cli-win32-x64\bin\wecom-cli.exe`
  - 导入追加子表：`sheet import --append-doc-id <docid> --doc-type sheet --file-name <name> --file-path <xlsx>`
  - 查/删/改名子表：`sheet get --docid <docid>` / `sheet subsheets delete --docid <docid> --sheet-id <id>` / `sheet subsheets rename --json '{"docid":"...","sheet":"...","name":"..."}'`
  - 上传图片 + 发群消息：`media upload --type image --file-path <png>` → `message aibot send --json '{"chat_id":"...","msg_type":"markdown|image",...}'`
- **浏览器自动化技能纪律**：
  - 全程复用单一工作标签页，不碰用户自用标签页；
  - `browser` 子代理默认使用 `inherit` 模型（避免 `flash` 触发 429）；
  - 修改 SQL 一次只发 1 张报表，逐张验证并 `page.reload()`；导出 CSV 一律走看板页。
- **截图渲染技能**：`openpyxl` 生成带公式和条件颜色的 Excel → Python 解析公式渲染 HTML → 无头 Chrome（`--headless=new --force-device-scale-factor=2 --window-size=1560,<H>`）截 2x Retina PNG → `read_file` 目视复核。
