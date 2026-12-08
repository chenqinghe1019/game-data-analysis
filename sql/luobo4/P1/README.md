# P1 内购 SQL（保存后版本）

两份文件取自 2026-12-08 数数保存后原生导出提取的 SQL，仅将换行统一为 LF，语句未修改，无调试 LIMIT；未在知识整理时重新执行。

| 文件 | 数数报告 | SHA256 |
|---|---:|---|
| [6469-paid-iap.sql](6469-paid-iap.sql) | 37_6469 | `6e9a8729d5e898d84a03c9c9d0ac0453008165fc05b56d782c5c2b1c93eb7f79` |
| [6470-organic-iap.sql](6470-organic-iap.sql) | 37_6470 | `e316b444763bc748dd0cebd6cbd250355f795acfed2309a78b6bfa1a0587a56b` |

口径、参数、JOIN 与成本快照处理、验证范围和广告收入缺口见 [P1_ACQUISITION.md](../../../knowledge/projects/luobo4/P1_ACQUISITION.md)。

正式版保留 `${PartDate:date1}`。数数需要配置 PartDate 参数 `date1`（显示名“新增日期”，默认 `recentDay='1-30'`）；直接执行静态 SQL 时可将该完整条件替换为明确的 cohort 日期条件，不能更改最早 cohort 的计算范围。

项目 37 的 `order_finish.pay_amount` 为元，不除 100，不添加美元换算；原生 `$part_date` 与 `${...}` 标识必须完整保留。不要将其他项目的支付规则套入这两份报告。

广告收入与汇总收入报告尚未完成，本目录不包含其占位 SQL。原始执行结果、业务金额、文档访问参数和本机授权信息不入库。
