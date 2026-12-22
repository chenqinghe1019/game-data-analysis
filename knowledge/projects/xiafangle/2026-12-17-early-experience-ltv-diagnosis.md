# 下方了 vs 一步两步｜前 14 天前期体验与 LTV 倍率深度诊断归档（2026-12-17）

status: historical-analysis（一次性专题诊断结论，不直接替代永久业务口径）
date: 2026-12-17
scope: 下方了（数数 41，`2026-11-23 ~ 2026-12-03` 满 D14 新增）vs 一步两步（数数 22，`2024-10-01 ~ 2024-10-31` 新增）；全渠道、角色维度（`#account_id`）、纯现金口径；严格清洗（首日过 1-3 + 剔除初始号 + 下方了剔除内充 `cohort_20260705_114557`）

## 1. 交付产物与数数报表索引

- **终版 6 页闭环 XLSX 报告**：`下方了vs一步两步_前期体验与LTV倍率深度诊断_重构终版_20261217.xlsx`（工作簿待归档；下表 SQL 源文件可读）
- **归档 SQL 目录**：`sql/xiafangle_early_exp_20261217/`

| 分析模块 | 数数报表 ID | 报表链接 | 归档 SQL |
|---|---|---|---|
| D1–D14 清洗剔内充 LTV 与留存 | `41_6598` | https://ta-data.feiyu.com/#/tga/ide/41_6598 | [clean_step1.sql](../../../sql/xiafangle_early_exp_20261217/clean_step1.sql) |
| 官方 `t_s_vip` 逐级动态 VIP 渗透（VIP0–VIP12+） | `41_6605` | https://ta-data.feiyu.com/#/tga/ide/41_6605 | [step5_vip_exact_d1_d14_v41_v22.sql](../../../sql/xiafangle_early_exp_20261217/step5_vip_exact_d1_d14_v41_v22.sql) |
| 分 R 档主线 3–30 关时长/失败/重挑/跳关 | `41_6600` | https://ta-data.feiyu.com/#/tga/ide/41_6600 | [clean_loc1.sql](../../../sql/xiafangle_early_exp_20261217/clean_loc1.sql) |
| 官方 5 层卡分类与钟馗 vs 托尔索 | `41_6601` | https://ta-data.feiyu.com/#/tga/ide/41_6601 | [clean_loc2.sql](../../../sql/xiafangle_early_exp_20261217/clean_loc2.sql) |
| 17 只核心生态位英雄分 R 档分天星级 | `41_6602` | https://ta-data.feiyu.com/#/tga/ide/41_6602 | [clean_loc3.sql](../../../sql/xiafangle_early_exp_20261217/clean_loc3.sql) |
| 肉鸽配置表英雄集中度与 6 级大招 | `41_6590` | https://ta-data.feiyu.com/#/tga/ide/41_6590 | [step6_xiafangle_rogue_config_deep_v41.sql](../../../sql/xiafangle_early_exp_20261217/step6_xiafangle_rogue_config_deep_v41.sql) |
| 分关卡段 Top10 英雄肉鸽点选与大招 | `41_6594` | https://ta-data.feiyu.com/#/tga/ide/41_6594 | [step6b_xiafangle_stage_hero_rogue_v41.sql](../../../sql/xiafangle_early_exp_20261217/step6b_xiafangle_stage_hero_rogue_v41.sql) |
| 验证 1：同 R 档推图深度 vs 跳关手打摩擦 | `41_6603` | https://ta-data.feiyu.com/#/tga/ide/41_6603 | [verify_q1_push_depth_vs_skip_v41_v22.sql](../../../sql/xiafangle_early_exp_20261217/verify_q1_push_depth_vs_skip_v41_v22.sql) |
| 验证 2：按核心光暗 C 获取状态对照留存与后续付费 | `41_6604` | https://ta-data.feiyu.com/#/tga/ide/41_6604 | [verify_q2_ld_carry_retention_v41_v22.sql](../../../sql/xiafangle_early_exp_20261217/verify_q2_ld_carry_retention_v41_v22.sql) |

## 2. 核心诊断结论摘要

1. **结果与留存**：D2 次留低 `-8.66%`（`35.04%` vs `43.70%`），且 **100% 来自免费（`-10.6%`）与微小R（`-3.7%`）**；中R 留存持平、大超R 留存反超（`99.0%` vs `98.5%`）。LTV 累计倍率在 D1–D5 领先（`2.89` vs `2.75`），但在 **D6–D7**（日阶梯差 `-0.05 / -0.02`）与 **D12–D13**（`-0.03 / -0.02`）两次掉队，D14 最终 `4.47` vs `4.67`（`-0.20`）。
2. **官方 VIP 逐级渗透**：D14 活跃盘子内 `VIP0(<6元)` 占 `51.39%`（步步 `40.45%`），从 **VIP1 到 VIP12+ 全部 12 级全线落后**，三大断层在 `VIP1–VIP2`、`VIP4–VIP5`（200–1k）及 `VIP9–VIP12+`（均约为步步一半）。
3. **推图深度与摩擦验证（41_6603）**：大超R 并非只靠跳关（跳关 `35.4%` 低于步步 `43.6%`），而是**纯手打关均失败仅 `0.56` 次（步步 `1.94` 次）**、深度卡关占比 `50.6%`（步步 `80.8%`），同花 >500 元 D14 推图达 **`168.4` 关（步步 `92.1` 关，近 2 倍）**，数值溢出严重。
4. **核心英雄生态位与锁卡池验证（41_6602 / 41_6604）**：
   - 首充火系 **妖狐妲己** 星级喂爆（大超R D14 `11.01星` vs 雪女 `7.69星`，`+3.32星`），搭配 `8.02星` 火刃剑圣提前打穿前期主线；
   - **锁卡池**导致 D7 活跃中 R 仅 **`9.3%`** 拿到核心光暗 C（嫦娥/瑶姬），而步步已达 **`51.6%`**（差 5.5 倍）；同档位历史对照中，已获取组的免费/微小R 留存高 `+15%~+25%`，中R 后续付费高 `+29%`，大超R 后续付费为 **`2.65倍`**。该差异来自按窗口活跃、同期累充档及获取状态分组的观察对比，尚无证据将差异归因于获取本身。
5. **肉鸽体验（41_6590 / 41_6594）**：6 关起单局涉及 `4.85–4.95` 个英雄、Top1 英雄集中度跌至 `30%`（雨露均沾），免费/付费 6 级大招均达 `92%–98%` 无体感差；前期 3–5 关无大招狗粮卡（黑/白无常）吃掉 `18.4%` 肉鸽点选权重。
