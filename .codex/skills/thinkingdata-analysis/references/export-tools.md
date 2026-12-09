# 原生导出与企微新表：可复用命令

2026-12-08。先读仓库 `knowledge/global/ta_wecom_exports.md` 和项目 FACTS；仓库不可用时见 [Canonical 指南](https://github.com/chenqinghe1019/game-data-analysis/blob/master/knowledge/global/ta_wecom_exports.md)。本工具是本次提炼的新工具，不是历史缺失的“数数看板采集器”。

## 1. 先本地生成和检查

无需数数或企微登录，Python 3.10+、标准库即可。命令中的输出目录选本机临时目录，业务 CSV 和检查点不要放到仓库。

```powershell
$tool = '.codex/skills/thinkingdata-analysis/scripts'
$run = Join-Path $env:TEMP 'ta-wecom-example'
python "$tool/ta_export.py" sample --out $run
python "$tool/ta_export.py" items --manifest "$run/manifest.json" --out "$run/plan.json"
```

`sample` 仅生成合成数据：两个商品人数 6、5，相同日全商品去重人数为8，而不是11。合成计划禁止线上发布。真实任务复制 manifest 结构，改成实际 CSV、两个月标签与观察日期；删除 synthetic 示例标记前必须核对数据来源，真实 manifest 明确 `synthetic: false`。

每个渠道的 `months` 必须恰好两份，顺序决定左右布局。每月字段：

| 字段 | 内容 |
| --- | --- |
| label | 显示的 cohort 月份 |
| cohort_start / cohort_end | 创角起止日，ISO 日期；完整时刻仍由原生界面确认 |
| observation_start / observation_end | 支付事件扫描窗口，覆盖末批用户第6日 |
| details | 一个全量 CSV 或互斥穷尽的分段 CSV 列表 |
| totals | 另去掉商品拆分后的逐日全商品去重 CSV |
| expected_rows | 原生页面可核实的完整记录数；不能填截断文件行数来绕过检查 |
| configuration_verified | 已核对主体、cohort、渠道、排除条件、金额分支后才写 true |

顶层还需记录 `through_date`（最后完整观察日）、`subject`、`age_property`、`channel_property`、`source_report`、`days:[0,1,2,3,4,5,6]`；渠道含 `filter_value` 与新表 `title`。末批创角日+6必须不晚于 through_date，不能仅凭计划扫描到了次月就补0。列名不同时用顶层 `columns` 覆盖 day/category/name/price/uv/amount 映射。

`items` 会检查行数、重复产品×日、UV 上界、各渠道各月各日金额对账（本例两渠道共28组），再生成每渠道一张31列计划。无法从 CSV 自动证明界面用了哪个渠道或创角筛选，manifest 只是操作者记录；仍应保留原生配置/截图或操作日志。

## 2. 留存检查

```powershell
python "$tool/ta_export.py" retention --csv "$run/retention.csv" `
  --date-column '新增日期' --base-column '新增' --segment-column 'R' `
  --day-column '当日=0' --day-column '第1日=1' `
  --through-date 2026-12-07 --value-kind rate --out "$run/retention-check.json"
```

列名按实际导出填写，所有观察列都显式映射；`rate` 接受 0～1 或带 `%` 的文本，`count` 检查人数≤初始人数。`through-date` 是最后完整观察日，不盲目采用系统今日。结果保留源 `raw` 和 `observed`；未来源0不转成“确认无留存”。阶段行单独跳过并计数；阶段分母、累计口径和单调性需另按任务核验。

## 3. 已授权新表发布及验收

真实 plan 由上一步生成并完成业务复核后，使用已授权的本机 WeCom CLI：

```powershell
python "$tool/wecom_publish.py" publish --plan "$run/plan.json" `
  --docid '<目标docid>' --state-dir "$run/publish-state"
python "$tool/wecom_publish.py" verify --plan "$run/plan.json" `
  --docid '<目标docid>' --state-dir "$run/publish-state"
```

CLI 默认在 `%LOCALAPPDATA%/GravityWeComReport/wecom-cli/node_modules/@wecom/cli/bin/wecom.js`；可以用 `--cli` 指定路径。工具不申请或转移登录授权，不保存授权材料。

只创建新 sheet；不按名字覆盖原 sheet，不修改旧 A/B。开始时快照全部旧表 A/B（含公式）；完成后逐格验证新表，并报告旧表并发变化。发现旧表差异不自动恢复。检查点内包含目标 docid 和业务数据，应留在本机。

相同命令可续写已知检查点，但会先核对已写前缀；出现目标被他人修改、同名表无本工具检查点、计划摘要变化或上次写入结果不明时停止。先核对真实线上状态和检查点，不能清空 journal 后盲目重试。工具不自动删除创建的表、不回滚其他人的修改。

## 4. 既有子表插列补数（增量补留存列）

当需要在已有企微留存页签中插入中间列（例如补齐 `15留`～`20留`、`22留`～`29留`、`31留`～`44留`）时，使用 `wecom_insert_cols.py`：

```powershell
python "$tool/wecom_insert_cols.py" `
  --docid '<目标docid>' --sheet '<sheet_id>' `
  --src-csv "$run/export.csv" `
  --cols '22留,23留,24留,25留,26留,27留,28留,29留' `
  --insert-before Y --key-range 'C{s}:C{e}' --src-key-cols 0 `
  --header-row 21 --end-row 263 --copy-style-from X --dry-run
```

- 默认将 `"12.34%"` 转为浮点小数 `0.1234` 写入，避免 `SUMPRODUCT` 把文本百分比按 `0` 计算；配合 `--copy-style-from` 自动同步相邻列的百分比格式。
- 支持复合键（如分首日 R 表传 `--key-range 'A{s}:B{e}' --src-key-cols 0,1`），并自动处理日期格式差异及 `850005` 限流退避。
- 去掉 `--dry-run` 才会执行线上插列与写入；若顶部存在依赖前一列的衰减公式，插列后需额外向右延展 1 列执行 `ranges autofill` 修复右移列分母。

## 5. 离线检查

```powershell
python "$tool/test_ta_export.py"
python "$tool/test_wecom_publish.py"
python "$tool/test_wecom_insert_cols.py"
```

这些检查不登录业务系统、不发线上请求；首次使用仍需按文档确认当前 CLI schema 和线上权限。
