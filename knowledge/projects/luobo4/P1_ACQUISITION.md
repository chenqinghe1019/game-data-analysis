# 萝卜4小游戏：P1 投放与自然量内购报表

status: current
last_verified: 2026-12-08
verification_scope: 当日保存后原生导出及执行结果验收；本文不是定时运行状态证明

## 范围与入口

需求源为《萝卜4小游戏》看板需求，文档 ID `e3_AXYAWAbvANACNlaZSbSfuTEWMPnDO`、sheet `BB08J2`。P1 第 7—12 行共六类：投放用户／自然量各分内购、广告、汇总收入。

**本次实际完成两份内购报告，广告及汇总收入四份仍未完成。** 已有资料没有可验证的广告收入金额事件、字段和单位，不能用观看次数、完播次数或内购收入替代广告收入。

| 看板／报告 | 状态与用途 |
|---|---|
| [投放数据 37_1430](https://ta-data.feiyu.com/#/panel/panel/37_1430_0) | 两份新增报告的目标看板，均整行展示 |
| [6469 投放用户内购](https://ta-data.feiyu.com/#/tga/ide/37_6469?currentProjectId=37) | [最终保存后 SQL](../../../sql/luobo4/P1/6469-paid-iap.sql)，137 列 |
| [6470 自然量内购](https://ta-data.feiyu.com/#/tga/ide/37_6470?currentProjectId=37) | [最终保存后 SQL](../../../sql/luobo4/P1/6470-organic-iap.sql)，101 列 |
| [引力引擎-ROI 37_1447](https://ta-data.feiyu.com/#/panel/panel/37_1447_0) | 3851 为原消耗来源，未改动 |

投放数据原报告 3793、3768 及成本原报告 3851 在当日保存前后导出中保持不变。默认新增日期参数为过去 30 天，`paramType=PartDate`、`paramName=date1`、`recentDay='1-30'`。

## 本报表口径

- 项目 37，表 `ta.v_user_37`、`ta.v_event_37`。沿用参考 3793 的 **open_id 账号＋用户表 first_login_time/1000 首登日**，不是 P0 `#user_id + register`。此差异限本组报告，不替换其他项目或旧大盘定义。
- 先把每个 `#account_id` 映射压一行，再按 open_id 取全历史最早首登时间；媒体随最早首登账号确定，同毫秒按账号排序。最后才应用 `${PartDate:date1}`，防止按查询区间重新定义新增。
- 媒体统一 lower/trim；NULL、空字符串、nature、natural 均归 nature。投放取非 nature，自然量取 nature。用户属性媒体不是历史事件时点归因；日后字段口径变化需重新核查。
- 内购为有效正金额 `order_finish.pay_amount` **原值，单位元**。不套用项目 41 的 `pay_log.payment/100`，不新增美元换算。按账号＋订单号全历史取最早完成记录；缺订单号按 UUID，双空记录保留并单独核查。去重后才限制支付观察日。订单不依赖同日登录事件。
- 订单去重后先汇总 open_id×支付日，再关联唯一账号 cohort，新增人数按 distinct open_id。排除支付日在 cohort 日之前的记录，避免原明细 JOIN 放大收入或把历史订单计入新增生命周期。
- 成本来自 `roi_ad_platform.ge_ad_cost`，沿用原 3851 原值。按归属日期＋APPID＋归一媒体取最新快照，**先排名，再筛最新正消耗**；不得先筛正值取回过期正成本。独立汇总日期×媒体后关联 cohort，避免把一笔成本乘以订单或人数。
- 收入截至昨日，cohort 最早 2025-10-30。成本更新分区从原 3851 的 2025-11-01 扫描，可采今日更新的历史日快照，成本归属日仍不晚于昨日。没有最新正消耗时成本及 ROI 为 NULL 并给状态；不把无对应新增的成本摊给别日或自然量。
- D1 含新增当天；DN 只在 cohort 日＋N−1≤昨日时展示，未成熟为 NULL。终身仅指**截至昨日已实现累计**，不预测未来。
- 生命周期节点为 1—14、21、30、45、60、75、90、105、120、135、150、180、210、240、270、300、330、360、终身。
- LTV＝累计收入／同 cohort 新增账号；ROI＝累计收入／同 cohort 日期媒体消耗。投放倍率相对首日 ROI，自然倍率相对首日 LTV；用未舍入金额求比，首日收入为零时倍率 NULL，缺成本时 ROI 倍率也为 NULL。金额和 LTV 两位，ROI 原始比率与倍率四位。

## 保存与复用经验

1. 原生 SQL 导出可能同时保存 `openQuery.visualView` 与顶层 `graph`。新增报告清理不适用的旧可视化字段，避免旧列造成 NaN；只添加已验收报告到原目标看板，不必另建同名看板。
2. 保留 `${PartDate:date1}`、`$part_date`、`#uuid` 等原生标识和分区谓词。日期参数是完整条件，不额外拼事件日期字段；不要把 cohort 选区间作为全部后续支付扫描区间。
3. 内部“终身”列使用 ASCII `r_life`。调试的 LIMIT 3 只限制输出，不代表底层聚合只扫描三行；正式保存 SQL 无 LIMIT。
4. 入库 SQL 取自保存后重新导出的 `published-6469.sql`、`published-6470.sql`，不是尚未执行的初稿。后续修改以这两份最终文件为起点，经过重算、重开及再次导出再替换。

## 当日证据与限制

本机证据目录：`%LOCALAPPDATA%/Temp/carrot4-t1-20261208/`。

- `boards-before.json`、`boards-after.json`：保存前后完整原生配置。
- `final-validation.json`：原三报告未改、新 6469/6470、目标 1430、布局及默认参数核对。
- `runtime-validation.json`：投放历史查询 63 行／137 列，自然量查询 30 行／101 列；分别执行 1558、370 个成熟指标校验。
- `release-qa.json`：当次“订单号和 UUID 双空”“成本无对应新增”检查均为零；这不是今后的永久数据承诺。
- `published-6469.sql`、`published-6470.sql`：保存后提取的 SQL，以最终语句归档（仅将换行统一为 LF）；业务结果和金额留本机，不入库。

本次知识整理只核对以上已有文件，没有重连线上查询，因此只能证明 2026-12-08 的当次交付状态。广告来源缺口继续保留，不能将六类 P1 全部标为已完成。
