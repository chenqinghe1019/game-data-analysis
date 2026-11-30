# 弯月勇者（数数 44）看板配置归档 · 2026-11-30

**仅配置核查，未执行SQL复算，也未修改线上。** 已保留原生空间filter，UI默认与部分依赖需补充；标签、虚拟属性、公共指标定义和权限以独立采证为准。

唯一报表 88 份，其中SQL 61 份；模型统计：`{'SQL_IDE': 61, 'EVENT': 14, 'RETENTION': 13}`。

[统计逻辑解读](INTERPRETATION.md) · [筛选补充](FILTERS.md) · [依赖核查](DEPENDENCIES.md) · [机器清单](inventory.json) · [原生导出（含notes）](source/native-export.json) · [侧栏实见证据](source/sidebar.json) · [完整看板配置](source/dashboard-configurations.json) · [敏感内容扫描记录](source/redactions.json)

## 空间 → 看板 → 报表

[点击后URL与UI默认筛选证据](source/ui-board-filters.json)

[个人文件夹实见证据](source/private-folders.json)

### reserved_default（个人容器）

- **[新增分析-首日体验](https://ta-data.feiyu.com/#/panel/panel/44_1985_0)**

  - [5565 首日关卡进度](reports/5565.md)

  - [5566 玩家新增战力构成](reports/5566.md)

  - [6028 关卡数据](reports/6028.md)

- **[新增分析-基础数据](https://ta-data.feiyu.com/#/panel/panel/44_1986_0)**

  - [5567 基础运营数据](reports/5567.md)

- **[新增分析-前7日推进（角色）](https://ta-data.feiyu.com/#/panel/panel/44_1988_0)**

  - [5571 【分首日付费R】新增后N日在线时长(1)](reports/5571.md)

  - [5572 【分首日付费R】新增n日关卡推进](reports/5572.md)

  - [5573 【分首日付费R】新增n日关卡推进-后续是否付费](reports/5573.md)

  - [5574 【分首日付费R】新增n日人均剩余资源](reports/5574.md)

  - [5575 【分首日付费R】新增n日关卡推进-是否持续付费](reports/5575.md)

  - [5591 【分首日付费R】新增n日海岛推进](reports/5591.md)

- **[新增分析-7日游戏进度（角色）](https://ta-data.feiyu.com/#/panel/panel/44_1989_0)**

  - [5575 【分首日付费R】新增n日关卡推进-是否持续付费](reports/5575.md)

  - [5576 【前7日体验】每天战力增长情况（首日付费R）](reports/5576.md)

  - [5577 前7日关卡进度（创角）](reports/5577.md)

  - [5578 前7日任务进度（创角）](reports/5578.md)

- **[叶峻嵘（进游转化观察）](https://ta-data.feiyu.com/#/panel/panel/44_1772_0)**

  - [4773 启动登录耗时明细](reports/4773.md)

  - [4777 启动到退出流失判断](reports/4777.md)

- **[首日付费分析](https://ta-data.feiyu.com/#/panel/panel/44_1783_0)**

  - [4813 首日破冰率-按礼包和付费层级](reports/4813.md)

  - [4814 首日付费分析-按礼包](reports/4814.md)

- **[前7日付费](https://ta-data.feiyu.com/#/panel/panel/44_1784_0)**

  - [4815 礼包购买情况-首日分析](reports/4815.md)

  - [4816 礼包类型购买情况-首日分析](reports/4816.md)

  - [4817 礼包类型破冰情况-首日分析](reports/4817.md)

  - [4818 礼包破冰情况-首日分析](reports/4818.md)

- **[首日主线节点](https://ta-data.feiyu.com/#/panel/panel/44_1786_0)**

- **[畅玩月卡购买前广告分析](https://ta-data.feiyu.com/#/panel/panel/44_1792_0)**

  - [4828 6.1-6.3新增-畅玩月卡购买前广告](reports/4828.md)

- **[欣华需求（进游转化）](https://ta-data.feiyu.com/#/panel/panel/44_1763_0)**

  - [4754 停留/跳过/进入战斗情况（进游剧情）](reports/4754.md)

  - [4756 引导触发](reports/4756.md)

  - [4758 前三关波次停留](reports/4758.md)

- **[静安需求（进游转化）](https://ta-data.feiyu.com/#/panel/panel/44_1765_0)**

  - [4723 新增前期关键行为转化（nb_open_id）](reports/4723.md)

  - [4724 【投放】主线关卡通关率（首日）](reports/4724.md)

- **[新增分析-留存LTV（openid）](https://ta-data.feiyu.com/#/panel/panel/44_1960_0)**

  - [5433 新增留存（openid）](reports/5433.md)

  - [5434 新增LTV（openid）](reports/5434.md)

  - [5435 付费留存（openid）](reports/5435.md)

  - [5436 付费渗透留存（openid）](reports/5436.md)

### 新增分析（项目空间）

- **[新增分析-7日付费（角色）](https://ta-data.feiyu.com/#/panel/panel/44_1979_0)**

  - [5536 礼包购买情况-首日分析(1)](reports/5536.md)

  - [5537 礼包类型购买情况-首日分析(1)](reports/5537.md)

  - [6046 首日付费路径观察](reports/6046.md)

  - [6322 付费项LTV贡献（礼包）](reports/6322.md)

- **[新增分析-7日增长（角色）](https://ta-data.feiyu.com/#/panel/panel/44_1991_0)**

  - [5571 【分首日付费R】新增后N日在线时长(1)](reports/5571.md)

  - [5584 新增后每日ARPPU（角色）-拆分付费分层](reports/5584.md)

  - [5585 流水增长（角色）-拆分付费分层](reports/5585.md)

  - [5586 新增后每日活跃付费率（角色）-拆分付费分层](reports/5586.md)

  - [5587 新增后累计付费率（角色）-拆分付费分层](reports/5587.md)

- **[新增分析-留存LTV（角色）](https://ta-data.feiyu.com/#/panel/panel/44_1990_0)**

  - [5579 新增LTV（角色）](reports/5579.md)

  - [5580 新增留存（角色）](reports/5580.md)

  - [5581 付费留存（角色）](reports/5581.md)

  - [5582 付费渗透留存（角色）](reports/5582.md)

  - [5583 新增LTV-分时段（角色）](reports/5583.md)

  - [6328 新增月卡付费留存](reports/6328.md)

- **[新增分析-流失定位（角色）](https://ta-data.feiyu.com/#/panel/panel/44_1987_0)**

  - [5568 第N日流失关卡分布](reports/5568.md)

  - [6028 关卡数据](reports/6028.md)

  - [6095 关卡数据（汇总）](reports/6095.md)

### 平台政策指标监控（项目空间）

- **[微小IOS流水占比监控](https://ta-data.feiyu.com/#/panel/panel/44_1844_0)**

  - [5018 每日ios支付占比-汇总](reports/5018.md)

  - [5019 每日ios支付占比-分场景](reports/5019.md)

### 客服空间（项目空间）

- **[全服玩家信息](https://ta-data.feiyu.com/#/panel/panel/44_1760_0)**

  - [4738 全服玩家信息](reports/4738.md)

### 游戏行为（项目空间）

- **[前7日游戏体验](https://ta-data.feiyu.com/#/panel/panel/44_1754_0)**

  - [4726 【前7日体验】每天战力增长情况（每日累计R）](reports/4726.md)

  - [4728 【前7日体验】主线关卡漏斗（战斗开始）（每日累计R）](reports/4728.md)

  - [4729 【前7日体验】主线关卡进度（最后一关）（每日累计R）](reports/4729.md)

  - [4730 前7日每日付费路径（每天）](reports/4730.md)

  - [4731 【前7日体验】主线关卡通关率（用来说明关卡难度）（默认创角首日）（每日累计R）](reports/4731.md)

  - [4732 【前7日体验】每天战斗数量（每日累计R）](reports/4732.md)

- **[英雄&阵容](https://ta-data.feiyu.com/#/panel/panel/44_1755_0)**

  - [4733 【英雄&阵容】英雄上阵率](reports/4733.md)

  - [6064 英雄人均最高星级-历史付费分层](reports/6064.md)

- **[流失](https://ta-data.feiyu.com/#/panel/panel/44_1756_0)**

  - [4734 首日流失最后行为序列](reports/4734.md)

- **[付费](https://ta-data.feiyu.com/#/panel/panel/44_1757_0)**

  - [4730 前7日每日付费路径（每天）](reports/4730.md)

  - [4735 首充对应关卡位置](reports/4735.md)

  - [5553 【首日付费分层】首充对应关卡位置](reports/5553.md)

- **[激励广告](https://ta-data.feiyu.com/#/panel/panel/44_1758_0)**

  - [4736 激励广告](reports/4736.md)

- **[在线人数](https://ta-data.feiyu.com/#/panel/panel/44_1759_0)**

  - [4737 【不分服】当天实时在线人数（1min刷新）](reports/4737.md)

### 微小-弯月勇者（项目空间）

- **[【微小】大盘数据](https://ta-data.feiyu.com/#/panel/panel/44_1748_0)**

  - [4703 大盘数据（nb_open_ID）](reports/4703.md)

  - [4704 【分媒体&服务器】大盘数据（nb_open_ID）](reports/4704.md)

  - [4705 【分媒体】大盘数据（nb_open_ID）](reports/4705.md)

- **[【微小】投放数据](https://ta-data.feiyu.com/#/panel/panel/44_1749_0)**

  - [4706 【分媒体&服务器】投放数据](reports/4706.md)

  - [4707 投放数据](reports/4707.md)

  - [4708 广告素材分析表（默认今日）](reports/4708.md)

  - [4709 【汇总】投放数据](reports/4709.md)

- **[【微小】留存](https://ta-data.feiyu.com/#/panel/panel/44_1750_0)**

  - [4710 注册留存（nb_open_ID）](reports/4710.md)

  - [4711 付费留存（nb_open_id）](reports/4711.md)

  - [4712 【分首日付费R】新增首日付费留存（nb_open_ID）](reports/4712.md)

  - [4713 【分媒体】注册留存（nb_open_ID）](reports/4713.md)

  - [4714 【分媒体】付费留存（nb_open_id）](reports/4714.md)

  - [4715 【分媒体】新增首日付费留存（nb_open_ID）](reports/4715.md)

  - [4716 新增首日付费留存（nb_open_ID）](reports/4716.md)

  - [4717 【分媒体】【分首日付费R】新增首日付费留存（nb_open_ID）](reports/4717.md)

- **[【微小】激活登录](https://ta-data.feiyu.com/#/panel/panel/44_1752_0)**

  - [4722 激活登录（排除剧情）](reports/4722.md)

  - [4723 新增前期关键行为转化（nb_open_id）](reports/4723.md)

  - [6326 1-1关键转化](reports/6326.md)

- **[【微小】LTV](https://ta-data.feiyu.com/#/panel/panel/44_1751_0)**

  - [4718 LTV（nb_open_ID）](reports/4718.md)

  - [4719 【分媒体】LTV（nb_open_ID）](reports/4719.md)

  - [4720 【分媒体】【分首日付费R】LTV（nb_open_ID）](reports/4720.md)

  - [4721 【分媒体】【分首日付费R】LTV（角色）](reports/4721.md)

- **[【微小】服务器生态](https://ta-data.feiyu.com/#/panel/panel/44_1753_0)**

  - [4725 【分是否滚服】服务器生态(1)](reports/4725.md)

  - [5679 【汇总】服务器生态](reports/5679.md)

### app-弯月勇者（项目空间）

- **[【app】大盘数据](https://ta-data.feiyu.com/#/panel/panel/44_2133_0)**

  - [4703 大盘数据（nb_open_ID）](reports/4703.md)

  - [4704 【分媒体&服务器】大盘数据（nb_open_ID）](reports/4704.md)

  - [4705 【分媒体】大盘数据（nb_open_ID）](reports/4705.md)

- **[【app】投放数据](https://ta-data.feiyu.com/#/panel/panel/44_2134_0)**

  - [4706 【分媒体&服务器】投放数据](reports/4706.md)

  - [4707 投放数据](reports/4707.md)

  - [4708 广告素材分析表（默认今日）](reports/4708.md)

  - [4709 【汇总】投放数据](reports/4709.md)

- **[【app】留存](https://ta-data.feiyu.com/#/panel/panel/44_2135_0)**

  - [4710 注册留存（nb_open_ID）](reports/4710.md)

  - [4711 付费留存（nb_open_id）](reports/4711.md)

  - [4712 【分首日付费R】新增首日付费留存（nb_open_ID）](reports/4712.md)

  - [4713 【分媒体】注册留存（nb_open_ID）](reports/4713.md)

  - [4714 【分媒体】付费留存（nb_open_id）](reports/4714.md)

  - [4715 【分媒体】新增首日付费留存（nb_open_ID）](reports/4715.md)

  - [4716 新增首日付费留存（nb_open_ID）](reports/4716.md)

  - [4717 【分媒体】【分首日付费R】新增首日付费留存（nb_open_ID）](reports/4717.md)

- **[【app】激活登录](https://ta-data.feiyu.com/#/panel/panel/44_2136_0)**

  - [4722 激活登录（排除剧情）](reports/4722.md)

  - [4723 新增前期关键行为转化（nb_open_id）](reports/4723.md)

  - [6326 1-1关键转化](reports/6326.md)

- **[【app】LTV](https://ta-data.feiyu.com/#/panel/panel/44_2137_0)**

  - [4718 LTV（nb_open_ID）](reports/4718.md)

  - [4719 【分媒体】LTV（nb_open_ID）](reports/4719.md)

  - [4720 【分媒体】【分首日付费R】LTV（nb_open_ID）](reports/4720.md)

  - [4721 【分媒体】【分首日付费R】LTV（角色）](reports/4721.md)

- **[【app】服务器生态](https://ta-data.feiyu.com/#/panel/panel/44_2138_0)**

  - [4725 【分是否滚服】服务器生态(1)](reports/4725.md)

  - [5679 【汇总】服务器生态](reports/5679.md)

### 抖小-弯月勇者（项目空间）

- **[【抖小】大盘数据](https://ta-data.feiyu.com/#/panel/panel/44_2211_0)**

  - [4703 大盘数据（nb_open_ID）](reports/4703.md)

  - [4704 【分媒体&服务器】大盘数据（nb_open_ID）](reports/4704.md)

  - [4705 【分媒体】大盘数据（nb_open_ID）](reports/4705.md)

- **[【抖小】投放数据](https://ta-data.feiyu.com/#/panel/panel/44_2212_0)**

  - [4706 【分媒体&服务器】投放数据](reports/4706.md)

  - [4707 投放数据](reports/4707.md)

  - [4708 广告素材分析表（默认今日）](reports/4708.md)

  - [4709 【汇总】投放数据](reports/4709.md)

- **[【抖小】留存](https://ta-data.feiyu.com/#/panel/panel/44_2213_0)**

  - [4710 注册留存（nb_open_ID）](reports/4710.md)

  - [4711 付费留存（nb_open_id）](reports/4711.md)

  - [4712 【分首日付费R】新增首日付费留存（nb_open_ID）](reports/4712.md)

  - [4713 【分媒体】注册留存（nb_open_ID）](reports/4713.md)

  - [4714 【分媒体】付费留存（nb_open_id）](reports/4714.md)

  - [4715 【分媒体】新增首日付费留存（nb_open_ID）](reports/4715.md)

  - [4716 新增首日付费留存（nb_open_ID）](reports/4716.md)

  - [4717 【分媒体】【分首日付费R】新增首日付费留存（nb_open_ID）](reports/4717.md)

- **[【抖小】激活登录](https://ta-data.feiyu.com/#/panel/panel/44_2214_0)**

  - [4722 激活登录（排除剧情）](reports/4722.md)

  - [4723 新增前期关键行为转化（nb_open_id）](reports/4723.md)

- **[【抖小】LTV](https://ta-data.feiyu.com/#/panel/panel/44_2215_0)**

  - [4718 LTV（nb_open_ID）](reports/4718.md)

  - [4719 【分媒体】LTV（nb_open_ID）](reports/4719.md)

  - [4720 【分媒体】【分首日付费R】LTV（nb_open_ID）](reports/4720.md)

  - [4721 【分媒体】【分首日付费R】LTV（角色）](reports/4721.md)

- **[【抖小】服务器生态](https://ta-data.feiyu.com/#/panel/panel/44_2216_0)**

  - [4725 【分是否滚服】服务器生态(1)](reports/4725.md)

  - [5679 【汇总】服务器生态](reports/5679.md)

### 外挂治理（项目空间）

- **[外挂治理V1](https://ta-data.feiyu.com/#/panel/panel/44_2259_0)**

  - [6339 外挂治理](reports/6339.md)

  - [6341 关卡伤害异常监测](reports/6341.md)

### 数据监控（项目空间）

未采到看板映射；保留此空间/容器，空侧栏不等同于权限充分或空间真实无内容。


## 全部唯一报告索引

| ID | 名称 | 模型 | 原生配置 | SQL |
|---|---|---|---|---|

|[4703](reports/4703.md)|大盘数据（nb_open_ID）|SQL_IDE|[JSON](reports/4703.json)|[SQL](sql/4703.sql)|

|[4704](reports/4704.md)|【分媒体&服务器】大盘数据（nb_open_ID）|SQL_IDE|[JSON](reports/4704.json)|[SQL](sql/4704.sql)|

|[4705](reports/4705.md)|【分媒体】大盘数据（nb_open_ID）|SQL_IDE|[JSON](reports/4705.json)|[SQL](sql/4705.sql)|

|[4706](reports/4706.md)|【分媒体&服务器】投放数据|SQL_IDE|[JSON](reports/4706.json)|[SQL](sql/4706.sql)|

|[4707](reports/4707.md)|投放数据|SQL_IDE|[JSON](reports/4707.json)|[SQL](sql/4707.sql)|

|[4708](reports/4708.md)|广告素材分析表（默认今日）|SQL_IDE|[JSON](reports/4708.json)|[SQL](sql/4708.sql)|

|[4709](reports/4709.md)|【汇总】投放数据|SQL_IDE|[JSON](reports/4709.json)|[SQL](sql/4709.sql)|

|[4710](reports/4710.md)|注册留存（nb_open_ID）|SQL_IDE|[JSON](reports/4710.json)|[SQL](sql/4710.sql)|

|[4711](reports/4711.md)|付费留存（nb_open_id）|SQL_IDE|[JSON](reports/4711.json)|[SQL](sql/4711.sql)|

|[4712](reports/4712.md)|【分首日付费R】新增首日付费留存（nb_open_ID）|SQL_IDE|[JSON](reports/4712.json)|[SQL](sql/4712.sql)|

|[4713](reports/4713.md)|【分媒体】注册留存（nb_open_ID）|SQL_IDE|[JSON](reports/4713.json)|[SQL](sql/4713.sql)|

|[4714](reports/4714.md)|【分媒体】付费留存（nb_open_id）|SQL_IDE|[JSON](reports/4714.json)|[SQL](sql/4714.sql)|

|[4715](reports/4715.md)|【分媒体】新增首日付费留存（nb_open_ID）|SQL_IDE|[JSON](reports/4715.json)|[SQL](sql/4715.sql)|

|[4716](reports/4716.md)|新增首日付费留存（nb_open_ID）|SQL_IDE|[JSON](reports/4716.json)|[SQL](sql/4716.sql)|

|[4717](reports/4717.md)|【分媒体】【分首日付费R】新增首日付费留存（nb_open_ID）|SQL_IDE|[JSON](reports/4717.json)|[SQL](sql/4717.sql)|

|[4718](reports/4718.md)|LTV（nb_open_ID）|SQL_IDE|[JSON](reports/4718.json)|[SQL](sql/4718.sql)|

|[4719](reports/4719.md)|【分媒体】LTV（nb_open_ID）|SQL_IDE|[JSON](reports/4719.json)|[SQL](sql/4719.sql)|

|[4720](reports/4720.md)|【分媒体】【分首日付费R】LTV（nb_open_ID）|SQL_IDE|[JSON](reports/4720.json)|[SQL](sql/4720.sql)|

|[4721](reports/4721.md)|【分媒体】【分首日付费R】LTV（角色）|SQL_IDE|[JSON](reports/4721.json)|[SQL](sql/4721.sql)|

|[4722](reports/4722.md)|激活登录（排除剧情）|SQL_IDE|[JSON](reports/4722.json)|[SQL](sql/4722.sql)|

|[4723](reports/4723.md)|新增前期关键行为转化（nb_open_id）|SQL_IDE|[JSON](reports/4723.json)|[SQL](sql/4723.sql)|

|[4724](reports/4724.md)|【投放】主线关卡通关率（首日）|SQL_IDE|[JSON](reports/4724.json)|[SQL](sql/4724.sql)|

|[4725](reports/4725.md)|【分是否滚服】服务器生态(1)|EVENT|[JSON](reports/4725.json)|—|

|[4726](reports/4726.md)|【前7日体验】每天战力增长情况（每日累计R）|SQL_IDE|[JSON](reports/4726.json)|[SQL](sql/4726.sql)|

|[4728](reports/4728.md)|【前7日体验】主线关卡漏斗（战斗开始）（每日累计R）|SQL_IDE|[JSON](reports/4728.json)|[SQL](sql/4728.sql)|

|[4729](reports/4729.md)|【前7日体验】主线关卡进度（最后一关）（每日累计R）|SQL_IDE|[JSON](reports/4729.json)|[SQL](sql/4729.sql)|

|[4730](reports/4730.md)|前7日每日付费路径（每天）|SQL_IDE|[JSON](reports/4730.json)|[SQL](sql/4730.sql)|

|[4731](reports/4731.md)|【前7日体验】主线关卡通关率（用来说明关卡难度）（默认创角首日）（每日累计R）|SQL_IDE|[JSON](reports/4731.json)|[SQL](sql/4731.sql)|

|[4732](reports/4732.md)|【前7日体验】每天战斗数量（每日累计R）|SQL_IDE|[JSON](reports/4732.json)|[SQL](sql/4732.sql)|

|[4733](reports/4733.md)|【英雄&阵容】英雄上阵率|SQL_IDE|[JSON](reports/4733.json)|[SQL](sql/4733.sql)|

|[4734](reports/4734.md)|首日流失最后行为序列|SQL_IDE|[JSON](reports/4734.json)|[SQL](sql/4734.sql)|

|[4735](reports/4735.md)|首充对应关卡位置|SQL_IDE|[JSON](reports/4735.json)|[SQL](sql/4735.sql)|

|[4736](reports/4736.md)|激励广告|SQL_IDE|[JSON](reports/4736.json)|[SQL](sql/4736.sql)|

|[4737](reports/4737.md)|【不分服】当天实时在线人数（1min刷新）|SQL_IDE|[JSON](reports/4737.json)|[SQL](sql/4737.sql)|

|[4738](reports/4738.md)|全服玩家信息|SQL_IDE|[JSON](reports/4738.json)|[SQL](sql/4738.sql)|

|[4754](reports/4754.md)|停留/跳过/进入战斗情况（进游剧情）|SQL_IDE|[JSON](reports/4754.json)|[SQL](sql/4754.sql)|

|[4756](reports/4756.md)|引导触发|SQL_IDE|[JSON](reports/4756.json)|[SQL](sql/4756.sql)|

|[4758](reports/4758.md)|前三关波次停留|SQL_IDE|[JSON](reports/4758.json)|[SQL](sql/4758.sql)|

|[4773](reports/4773.md)|启动登录耗时明细|SQL_IDE|[JSON](reports/4773.json)|[SQL](sql/4773.sql)|

|[4777](reports/4777.md)|启动到退出流失判断|SQL_IDE|[JSON](reports/4777.json)|[SQL](sql/4777.sql)|

|[4813](reports/4813.md)|首日破冰率-按礼包和付费层级|SQL_IDE|[JSON](reports/4813.json)|[SQL](sql/4813.sql)|

|[4814](reports/4814.md)|首日付费分析-按礼包|SQL_IDE|[JSON](reports/4814.json)|[SQL](sql/4814.sql)|

|[4815](reports/4815.md)|礼包购买情况-首日分析|EVENT|[JSON](reports/4815.json)|—|

|[4816](reports/4816.md)|礼包类型购买情况-首日分析|EVENT|[JSON](reports/4816.json)|—|

|[4817](reports/4817.md)|礼包类型破冰情况-首日分析|EVENT|[JSON](reports/4817.json)|—|

|[4818](reports/4818.md)|礼包破冰情况-首日分析|EVENT|[JSON](reports/4818.json)|—|

|[4828](reports/4828.md)|6.1-6.3新增-畅玩月卡购买前广告|SQL_IDE|[JSON](reports/4828.json)|[SQL](sql/4828.sql)|

|[5018](reports/5018.md)|每日ios支付占比-汇总|EVENT|[JSON](reports/5018.json)|—|

|[5019](reports/5019.md)|每日ios支付占比-分场景|EVENT|[JSON](reports/5019.json)|—|

|[5433](reports/5433.md)|新增留存（openid）|RETENTION|[JSON](reports/5433.json)|—|

|[5434](reports/5434.md)|新增LTV（openid）|RETENTION|[JSON](reports/5434.json)|—|

|[5435](reports/5435.md)|付费留存（openid）|RETENTION|[JSON](reports/5435.json)|—|

|[5436](reports/5436.md)|付费渗透留存（openid）|RETENTION|[JSON](reports/5436.json)|—|

|[5536](reports/5536.md)|礼包购买情况-首日分析(1)|EVENT|[JSON](reports/5536.json)|—|

|[5537](reports/5537.md)|礼包类型购买情况-首日分析(1)|EVENT|[JSON](reports/5537.json)|—|

|[5553](reports/5553.md)|【首日付费分层】首充对应关卡位置|SQL_IDE|[JSON](reports/5553.json)|[SQL](sql/5553.sql)|

|[5565](reports/5565.md)|首日关卡进度|EVENT|[JSON](reports/5565.json)|—|

|[5566](reports/5566.md)|玩家新增战力构成|SQL_IDE|[JSON](reports/5566.json)|[SQL](sql/5566.sql)|

|[5567](reports/5567.md)|基础运营数据|EVENT|[JSON](reports/5567.json)|—|

|[5568](reports/5568.md)|第N日流失关卡分布|SQL_IDE|[JSON](reports/5568.json)|[SQL](sql/5568.sql)|

|[5571](reports/5571.md)|【分首日付费R】新增后N日在线时长(1)|SQL_IDE|[JSON](reports/5571.json)|[SQL](sql/5571.sql)|

|[5572](reports/5572.md)|【分首日付费R】新增n日关卡推进|SQL_IDE|[JSON](reports/5572.json)|[SQL](sql/5572.sql)|

|[5573](reports/5573.md)|【分首日付费R】新增n日关卡推进-后续是否付费|SQL_IDE|[JSON](reports/5573.json)|[SQL](sql/5573.sql)|

|[5574](reports/5574.md)|【分首日付费R】新增n日人均剩余资源|SQL_IDE|[JSON](reports/5574.json)|[SQL](sql/5574.sql)|

|[5575](reports/5575.md)|【分首日付费R】新增n日关卡推进-是否持续付费|SQL_IDE|[JSON](reports/5575.json)|[SQL](sql/5575.sql)|

|[5576](reports/5576.md)|【前7日体验】每天战力增长情况（首日付费R）|SQL_IDE|[JSON](reports/5576.json)|[SQL](sql/5576.sql)|

|[5577](reports/5577.md)|前7日关卡进度（创角）|EVENT|[JSON](reports/5577.json)|—|

|[5578](reports/5578.md)|前7日任务进度（创角）|EVENT|[JSON](reports/5578.json)|—|

|[5579](reports/5579.md)|新增LTV（角色）|RETENTION|[JSON](reports/5579.json)|—|

|[5580](reports/5580.md)|新增留存（角色）|RETENTION|[JSON](reports/5580.json)|—|

|[5581](reports/5581.md)|付费留存（角色）|RETENTION|[JSON](reports/5581.json)|—|

|[5582](reports/5582.md)|付费渗透留存（角色）|RETENTION|[JSON](reports/5582.json)|—|

|[5583](reports/5583.md)|新增LTV-分时段（角色）|RETENTION|[JSON](reports/5583.json)|—|

|[5584](reports/5584.md)|新增后每日ARPPU（角色）-拆分付费分层|RETENTION|[JSON](reports/5584.json)|—|

|[5585](reports/5585.md)|流水增长（角色）-拆分付费分层|RETENTION|[JSON](reports/5585.json)|—|

|[5586](reports/5586.md)|新增后每日活跃付费率（角色）-拆分付费分层|RETENTION|[JSON](reports/5586.json)|—|

|[5587](reports/5587.md)|新增后累计付费率（角色）-拆分付费分层|RETENTION|[JSON](reports/5587.json)|—|

|[5591](reports/5591.md)|【分首日付费R】新增n日海岛推进|SQL_IDE|[JSON](reports/5591.json)|[SQL](sql/5591.sql)|

|[5679](reports/5679.md)|【汇总】服务器生态|EVENT|[JSON](reports/5679.json)|—|

|[6028](reports/6028.md)|关卡数据|SQL_IDE|[JSON](reports/6028.json)|[SQL](sql/6028.sql)|

|[6046](reports/6046.md)|首日付费路径观察|SQL_IDE|[JSON](reports/6046.json)|[SQL](sql/6046.sql)|

|[6064](reports/6064.md)|英雄人均最高星级-历史付费分层|SQL_IDE|[JSON](reports/6064.json)|[SQL](sql/6064.sql)|

|[6095](reports/6095.md)|关卡数据（汇总）|SQL_IDE|[JSON](reports/6095.json)|[SQL](sql/6095.sql)|

|[6322](reports/6322.md)|付费项LTV贡献（礼包）|SQL_IDE|[JSON](reports/6322.json)|[SQL](sql/6322.sql)|

|[6326](reports/6326.md)|1-1关键转化|SQL_IDE|[JSON](reports/6326.json)|[SQL](sql/6326.sql)|

|[6328](reports/6328.md)|新增月卡付费留存|SQL_IDE|[JSON](reports/6328.json)|[SQL](sql/6328.sql)|

|[6339](reports/6339.md)|外挂治理|SQL_IDE|[JSON](reports/6339.json)|[SQL](sql/6339.sql)|

|[6341](reports/6341.md)|关卡伤害异常监测|SQL_IDE|[JSON](reports/6341.json)|[SQL](sql/6341.sql)|


## 重建与边界

本目录是可重建的仓库知识快照，不是生产入口。脚本只读采集文件并生成归档，不登录数数、不启停小时报、不推送消息。看板ID仅用侧栏实见href结合空间/名称匹配，歧义保留未确定；线上链接优先用相同href和名称对应的真实点击后URL，未采到时保留侧栏href，不推测路由后缀。原生导出中的ID或notes不得替代该映射。

在仓库根目录执行：

```powershell
python scripts/build-ta-dashboard-audit.py
# 从本机新采集文件重建本次快照：
python scripts/build-ta-dashboard-audit.py --input-dir <采集目录>
```

凭据式字段如被发现会删除/脱敏，具体路径记于source/redactions.json；无删除时记录0。全部配置包括notes保留，说明文字仅作历史配置证据。SQL参数保持原样；本次未将历史日期或未执行查询标为验证通过。
