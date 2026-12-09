# 2026-12-08：抖小/微小新增首日付费留存补齐 2～45 日与既有子表插列复用

status: historical
recorded_on: 2026-12-08
scope: 下方了项目（41）数数 SQL 留存报表补列、看板打包导出与企微既有子表插列补数

## 已完成事项

1. **数数 SQL 报表补齐连续 `2留`～`45留`**：
   - `41_4156`（`新增首日付费留存（nb_open_ID）`）与 `41_3916`（`【分首日付费R】新增首日付费留存（nb_open_ID）`）均在 `14留`、`21留`、`30留`、`45留` 之间补齐 `15留`～`20留`、`22留`～`29留`、`31留`～`44留`，计算验证并通过「更新报表」保存，抖小（`41_2066_0`）与微小（`41_1466_0`）两看板同步生效。
2. **企微文档 4 个页签同步补齐（`wecom-cli`）**：
   - `LXGycq`（`【抖小】新增首日付费留存`，79 行）、`D0f8c5`（`【微小】新增首日付费留存`，242 行 + 顶部第 1～8 行月汇总与第 11～16 行衰减率公式）、`kVkKvf`（`【抖小】分首日R新增首日付费留存`，601 行）、`hLAw4W`（`【微小】分首日R新增首日付费留存`，1,590 行）均按业务键 1:1 匹配写入，0 缺失。
   - 修复了 `D0f8c5` 写入百分比文本导致 `SUMPRODUCT` 归零的问题（改为数值写入 + `only_fill_style` 样式同步），以及插列后右侧相邻衰减列（`21留`、`30留`）分母未自动更新的问题。

## 本次固化的复用产出

- 脚本：[wecom_insert_cols.py](../../../.codex/skills/thinkingdata-analysis/scripts/wecom_insert_cols.py) 与单测 [test_wecom_insert_cols.py](../../../.codex/skills/thinkingdata-analysis/scripts/test_wecom_insert_cols.py)
- 知识与手册：[ta_wecom_exports.md](../../../knowledge/global/ta_wecom_exports.md)、[export-tools.md](../../../.codex/skills/thinkingdata-analysis/references/export-tools.md)
