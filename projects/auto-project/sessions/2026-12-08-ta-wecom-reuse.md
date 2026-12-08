# 2026-12-07～08：数数/企微交付与复用整理

status: historical
recorded_on: 2026-12-08
scope: 本会话已有文件和回读证据；整理时不重连线上，不代表后续持续运行

## 已交付与证据

本机路径以 Windows `%TEMP%` 为根；只保存定位和核验摘要，原 CSV、业务金额及逐批回执留本机。

| 任务 | 当次已验证结果 | 本机证据 |
| --- | --- | --- |
| 原注册/付费留存四表补充 | 4表源行244/79/249/79；40,628格写入、786原A/B公式保持 | `wecom-retention-20261207/验收记录.json`、各表 before/after、`sync.py` |
| nb_open_id 新增后30日累计付费 | 原生留存6456已保存、重开；累计人数单调及渠道合计核验；标签早期“至昨日”后来调整，旧配置不当最新规则 | `ta-cumulative-payers-20261207/validation.json` |
| 两渠道30日付费渗透 | 351条、291成熟+60暂计；无空与公式核验，保留暂计说明 | 同目录 `two-channel/full-validation.json`、`full-after.json` |
| 分首日R新增首日付费留存 | 3916原生报表；抖601/微1590条，源值与未成熟标记核验通过、旧AB一致 | 同目录 `r-retention/validation.json`、`r_retention.py` |
| 新增首日付费留存两张新表 | 4156；抖79/微242条，源值、无空校验通过；原微小注册表发生并发变化，保留不回滚 | `new-firstday-payer-retention-20261208/validation.json`；同上目录 `firstday_retention.py` |
| 两渠道10/11月创角0～6日付费项 | 5107原生定义；4份明细1052/1000/1046/1032条，28组逐日金额全部与独立总计对平；抖246/微247商品，两个新表逐格回读一致 | `payment-items-oct-nov-20261208/extraction-manifest.json`、`plan.json`、`validation.json`、`source-5107.json` |
| 萝卜4投放P1 | 在37_1430新增6469/6470两份内购分析；广告/汇总四份未完成，广告收入事件及单位仍缺 | `carrot4-t1-20261208/final-validation.json`、`runtime-validation.json`、`release-qa.json`、`published-*.sql` |

礼包项交付的新 sheet 为 `88yFtz`、`N3TWRR`。这次核对又发现原 `D0f8c5` 首日付费留存 A/B 在操作期间由243行变为263行、内容与公式均发生变化。写入脚本有仅新ID的限制，变化只记录，不据此倒退原表或声称“所有原表完全未变”。它与前一任务的 `r46cy9` 并发变化是两次独立检查，不要混在一起。

6456 的原生累计使用 nb_open_id 首次正额付费标签并限定为事件当天，避免把重复付款者跨日再次计入累计人数。此点来自当次验证文件；标签范围和线上当前设置日后需重新回读，不能照抄早期人数/标签快照。

## 这次固化的入口

- [共用原生导出/企微规则](../../../knowledge/global/ta_wecom_exports.md)
- [项目41礼包项字段与隐藏金额分支](../../../knowledge/projects/xiafangle/PAYMENT_ITEMS.md)
- [萝卜4 P1口径及未完成项](../../../knowledge/projects/luobo4/P1_ACQUISITION.md)，两份保存后最终SQL已归档
- [工具手册](../../../.codex/skills/thinkingdata-analysis/references/export-tools.md)：`ta_export.py` 离线校验/计划；`wecom_publish.py` 新表发布/断点/回读

原临时脚本包含硬编码日期、docid、文件名和个别已授权删除操作，未作为通用生产脚本原样发布。本次新工具为独立提炼，默认本地生成计划，只在明确调用 publish 时写新表，合成样例禁止发布。

## 验收边界

新工具在合成样例和本次真实本地导出上做离线验证，发布链通过 mock 测试；整理时未重复创建企微表，也没有宣称新封装已经再次线上实跑。既有交付的在线成功证据属于当时的临时实现。脚本/技能包同步不等于安装本机技能或发布云端插件。
