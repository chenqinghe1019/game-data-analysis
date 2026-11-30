# 下方了（数数 41）看板配置归档 · 2026-11-30

**仅配置核查，未执行SQL复算，也未修改线上。** 已保留原生空间filter，UI默认与部分依赖需补充；标签、虚拟属性、公共指标定义和权限以独立采证为准。

唯一报表 205 份，其中SQL 150 份；模型统计：`{'SQL_IDE': 150, 'EVENT': 39, 'RETENTION': 16}`。

[统计逻辑解读](INTERPRETATION.md) · [筛选补充](FILTERS.md) · [依赖核查](DEPENDENCIES.md) · [机器清单](inventory.json) · [原生导出（含notes）](source/native-export.json) · [侧栏实见证据](source/sidebar.json) · [完整看板配置](source/dashboard-configurations.json) · [敏感内容扫描记录](source/redactions.json)

## 空间 → 看板 → 报表

[点击后URL与UI默认筛选证据](source/ui-board-filters.json)

[个人文件夹实见证据](source/private-folders.json)

### reserved_default（个人容器）

- **[林仕杰需求](https://ta-data.feiyu.com/#/panel/panel/41_2000_0)**

  - [5636 【转端包-字节】大盘数据（openid）](reports/5636.md)

  - [5709 【转端包-自然量】大盘数据（openid）](reports/5709.md)

  - [5751 【转端包】新增LTV](reports/5751.md)

- **[夏日海滩（支付宝）](https://ta-data.feiyu.com/#/panel/panel/41_2261_0)**

  - [5856 商店购买-夏日海滩](reports/5856.md)

  - [5942 钻石商店购买-夏日海滩](reports/5942.md)

- **[投放付费调控观察](https://ta-data.feiyu.com/#/panel/panel/41_1932_0)**

  - [5266 媒体付费频次观察](reports/5266.md)

  - [5269 媒体玩家付费序列观察](reports/5269.md)

  - [5292 新增玩家累计付费金额（角色）](reports/5292.md)

  - [5293 新增玩家累计付费次数（角色）](reports/5293.md)

- **[新增分析-首日体验](https://ta-data.feiyu.com/#/panel/panel/41_1850_0)**

  - [5034 首日关卡进度](reports/5034.md)

  - [5531 玩家新增战力构成](reports/5531.md)

- **[新增分析-基础数据](https://ta-data.feiyu.com/#/panel/panel/41_1902_0)**

  - [5203 基础运营数据](reports/5203.md)

- **[新增分析-流失定位（角色）](https://ta-data.feiyu.com/#/panel/panel/41_1903_0)**

  - [5205 第N日流失关卡分布](reports/5205.md)

  - [5238 关卡渗透](reports/5238.md)

  - [5252 关卡停留留存分析](reports/5252.md)

  - [5795 关卡停留](reports/5795.md)

- **[新增分析-前7日推进（角色）](https://ta-data.feiyu.com/#/panel/panel/41_1877_0)**

  - [4790 【分首日付费R】新增后N日在线时长](reports/4790.md)

  - [5094 【分首日付费R】新增n日关卡推进](reports/5094.md)

  - [5108 【分首日付费R】新增n日关卡推进-后续是否付费](reports/5108.md)

  - [5112 【分首日付费R】新增n日人均剩余资源](reports/5112.md)

  - [5127 【分首日付费R】新增n日关卡推进-是否持续付费](reports/5127.md)

- **[新增分析-留存LTV（openid）](https://ta-data.feiyu.com/#/panel/panel/41_1781_0)**

  - [4981 新增留存（openid）](reports/4981.md)

  - [4982 新增LTV（openid）](reports/4982.md)

  - [4986 付费留存（openid）](reports/4986.md)

  - [5009 付费渗透留存（openid）](reports/5009.md)

  - [5429 新增后N日人均付费](reports/5429.md)

- **[新增分析-7日游戏进度（角色）](https://ta-data.feiyu.com/#/panel/panel/41_1841_0)**

  - [4977 【前7日体验】每天战力增长情况（首日付费R）](reports/4977.md)

  - [5041 前7日关卡进度（创角）](reports/5041.md)

  - [5127 【分首日付费R】新增n日关卡推进-是否持续付费](reports/5127.md)

  - [5191 前7日任务进度（创角）](reports/5191.md)

- **[下方了（进游转化观察）](https://ta-data.feiyu.com/#/panel/panel/41_1773_0)**

  - [4774 启动登录耗时明细](reports/4774.md)

### 黄曼茜kk-移交工作（个人容器）

- **[【微小】每日数据](https://ta-data.feiyu.com/#/panel/panel/41_1461_0)**

- **[在线时长](https://ta-data.feiyu.com/#/panel/panel/41_1474_0)**

  - [3953 在线时长](reports/3953.md)

- **[战斗](https://ta-data.feiyu.com/#/panel/panel/41_1481_0)**

  - [3936 开始战斗](reports/3936.md)

- **[首日后承接问题](https://ta-data.feiyu.com/#/panel/panel/41_1727_0)**

  - [4638 【角色】大盘指标表（LTV&留存）](reports/4638.md)

  - [4639 【角色】首日付费档位表现表（LTV&留存）](reports/4639.md)

  - [4640 首日付费档位的“档位跃迁表”](reports/4640.md)

### 空间-全渠道-一步两步（个人容器）

- **[服务器生态](https://ta-data.feiyu.com/#/panel/panel/41_2041_0)**

  - [5745 服务器生态（角色维度）（滚服标签次日生效）](reports/5745.md)

  - [5746 【今日实时】服务器生态（角色维度）](reports/5746.md)

- **[新增（激活—>登录—>关键行为](https://ta-data.feiyu.com/#/panel/panel/41_2042_0)**

  - [5747 激活登录(1)](reports/5747.md)

  - [5748 【openid】首次登录—战斗—付费转化](reports/5748.md)

  - [5749 新增前期关键行为转化（nb_open_id）(1)](reports/5749.md)

### 支付宝-考试（项目空间）

- **[考试数据](https://ta-data.feiyu.com/#/panel/panel/41_2178_0)**

  - [5203 基础运营数据](reports/5203.md)

### 新增分析（项目空间）

- **[新增分析-留存LTV（角色）](https://ta-data.feiyu.com/#/panel/panel/41_1838_0)**

  - [4983 新增LTV（角色）](reports/4983.md)

  - [4984 新增留存（角色）](reports/4984.md)

  - [4985 付费留存（角色）](reports/4985.md)

  - [5010 付费渗透留存（角色）](reports/5010.md)

  - [5040 新增LTV-分时段（角色）](reports/5040.md)

  - [6258 付费留存分析](reports/6258.md)

- **[新增分析-7日付费（角色）](https://ta-data.feiyu.com/#/panel/panel/41_1853_0)**

  - [4824 礼包购买情况-首日分析](reports/4824.md)

  - [4825 礼包类型购买情况-首日分析](reports/4825.md)

  - [5107 礼包购买情况（含代币支付）-首日分析](reports/5107.md)

  - [5165 礼包类型购买情况（含代币支付）-首日分析](reports/5165.md)

  - [5290 单价付费情况-首日分析](reports/5290.md)

  - [5695 付费项LTV贡献（小类）](reports/5695.md)

  - [5696 付费项LTV贡献（含未成熟）](reports/5696.md)

  - [6043  付费路径观察 ](reports/6043.md)

- **[新增分析-7日增长（角色）](https://ta-data.feiyu.com/#/panel/panel/41_1854_0)**

  - [5046 新增后每日ARPPU（角色）-拆分付费分层](reports/5046.md)

  - [5047 流水增长（角色）-拆分付费分层](reports/5047.md)

  - [5062 新增后每日活跃付费率（角色）-拆分付费分层](reports/5062.md)

  - [5097 新增后累计付费率（角色）-拆分付费分层](reports/5097.md)

### VIP-用户运营（项目空间）

- **[VIP流失预警](https://ta-data.feiyu.com/#/panel/panel/41_2025_0)**

  - [5665 VIP流失预警（2000+）](reports/5665.md)

- **[VIP已流失](https://ta-data.feiyu.com/#/panel/panel/41_2027_0)**

  - [5667 【VIP】【分R】流失规模](reports/5667.md)

  - [5669 【VIP】流失名单（累充2000+）](reports/5669.md)

  - [5670 【VIP】【分赛季】流失规模](reports/5670.md)

- **[全服玩家充值信息](https://ta-data.feiyu.com/#/panel/panel/41_2187_0)**

  - [6120 【查询】玩家每天充值金额](reports/6120.md)

### 活动统计（项目空间）

- **[S3进入增长](https://ta-data.feiyu.com/#/panel/panel/41_2264_0)**

- **[SLG活跃付费](https://ta-data.feiyu.com/#/panel/panel/41_2232_0)**

  - [6248 SLG整体表现](reports/6248.md)

  - [6251 SLG礼包购买](reports/6251.md)

  - [6255 SLG留存表现](reports/6255.md)

  - [6256 SLG回访率（按VIP等级）](reports/6256.md)

  - [6299 SLG整体表现-拆分合服](reports/6299.md)

  - [6303 SLG回访率（按VIP等级）-拆分合服](reports/6303.md)

  - [6307 SLG第二批826–1040服付费对比（剔除指定小类及关服日）](reports/6307.md)

- **[活动看板（模板）](https://ta-data.feiyu.com/#/panel/panel/41_1894_0)**

  - [5387 活动基础数据（筛选完整参与玩家）](reports/5387.md)

  - [5391 活动礼包购买](reports/5391.md)

  - [5392 活动付费分层](reports/5392.md)

  - [5414 活动兑换商店购买](reports/5414.md)

  - [5427 活动货币获取情况](reports/5427.md)

  - [5830 活动基础数据（分开启天数对比）](reports/5830.md)

- **[卡池看板（模板）](https://ta-data.feiyu.com/#/panel/panel/41_1958_0)**

  - [5430 卡池基本数据](reports/5430.md)

  - [5600 卡池付费分层](reports/5600.md)

  - [5601 卡池礼包购买](reports/5601.md)

- **[万圣节活动](https://ta-data.feiyu.com/#/panel/panel/41_2186_0)**

  - [6118 活动基础数据-万圣节活动](reports/6118.md)

  - [6119 礼包付费-万圣节活动](reports/6119.md)

  - [6144 活动兑换商店购买（万圣节活动）](reports/6144.md)

  - [6145 活动货币获取情况（万圣节活动）](reports/6145.md)

- **[夏日海滩](https://ta-data.feiyu.com/#/panel/panel/41_2084_0)**

  - [5853 活动基础数据-夏日海滩](reports/5853.md)

  - [5854 礼包付费-夏日海滩](reports/5854.md)

  - [5855 钻石存量变化](reports/5855.md)

  - [5856 商店购买-夏日海滩](reports/5856.md)

  - [5857 夏日海滩人均充值、钻石消耗-分海星获取](reports/5857.md)

  - [5858 红皮获取资源情况-夏日海滩](reports/5858.md)

  - [5859 抽奖概率-夏日海滩](reports/5859.md)

- **[闹诡金矿](https://ta-data.feiyu.com/#/panel/panel/41_1959_0)**

  - [5431 闹诡金矿基础数据-分天](reports/5431.md)

  - [5432 闹诡金矿基础数据-汇总](reports/5432.md)

- **[押镖](https://ta-data.feiyu.com/#/panel/panel/41_2076_0)**

- **[双战令](https://ta-data.feiyu.com/#/panel/panel/41_2164_0)**

  - [6079 双战令基础数据（筛选完整参与玩家）](reports/6079.md)

  - [6080 双战令英雄星级分布付费率](reports/6080.md)

  - [6082 双战令拆分养成、VIP等级（筛选完整参与玩家）](reports/6082.md)

### 数据监控-ROI数据（项目空间）

- **[引力ROI报表](https://ta-data.feiyu.com/#/panel/panel/41_1942_0)**

  - [5326 【引力】分媒体平台](reports/5326.md)

  - [5327 【引力】分媒体平台&投手](reports/5327.md)

  - [5328 【引力】分媒体平台&投手&广告主账号ID](reports/5328.md)

  - [5329 【引力】分媒体平台_再归因](reports/5329.md)

  - [5330 【引力】分媒体平台&投手_再归因](reports/5330.md)

  - [5331 【引力】分媒体平台&投手&广告主账号ID_再归因](reports/5331.md)

### 数据监控与预估（项目空间）

- **[数据监控+roi](https://ta-data.feiyu.com/#/panel/panel/41_1931_0)**

  - [5263 消耗数据](reports/5263.md)

  - [5264 【月度查询用】【分包体】每日流水构成](reports/5264.md)

  - [5265 《下方了》投放数据监控（全）](reports/5265.md)

  - [5267 《下方了》投放数据监控（分媒体）](reports/5267.md)

  - [5271 【引力消耗+数数付费】分包体ROI](reports/5271.md)

  - [5272 【引力消耗+数数付费】分包体&媒体ROI](reports/5272.md)

  - [5274 【注册留存】分包体](reports/5274.md)

  - [5275 【付费留存】分包体](reports/5275.md)

### 外挂治理（项目空间）

- **[外挂治理V1](https://ta-data.feiyu.com/#/panel/panel/41_1916_0)**

  - [5240 外挂治理](reports/5240.md)

  - [5804 战力异常监测（需要再人工确认一下）](reports/5804.md)

  - [6181 关卡伤害异常监测](reports/6181.md)

### 平台政策指标监控（项目空间）

- **[微小IOS流水占比监控](https://ta-data.feiyu.com/#/panel/panel/41_1842_0)**

  - [5013 每日ios支付占比-汇总](reports/5013.md)

  - [5014 每日ios支付占比-分场景](reports/5014.md)

### 客服空间（项目空间）

- **[全服玩家信息](https://ta-data.feiyu.com/#/panel/panel/41_1534_0)**

  - [4136 全服玩家信息](reports/4136.md)

  - [4779 玩家战力变化原因](reports/4779.md)

- **[大R流失风险监控（测试）](https://ta-data.feiyu.com/#/panel/panel/41_1929_0)**

  - [5261 大超R流失监控](reports/5261.md)

### 游戏行为（项目空间）

- **[资源监控](https://ta-data.feiyu.com/#/panel/panel/41_1968_0)**

  - [5484 道具监控](reports/5484.md)

  - [5485 英雄监控](reports/5485.md)

  - [5486 战力监控](reports/5486.md)

- **[关卡调整监控](https://ta-data.feiyu.com/#/panel/panel/41_1917_0)**

  - [5238 关卡渗透](reports/5238.md)

  - [5244 关卡调整监控](reports/5244.md)

- **[前7日游戏体验](https://ta-data.feiyu.com/#/panel/panel/41_1533_0)**

  - [4130 【前7日体验】每天战力增长情况（累计付费R）](reports/4130.md)

  - [4131 【前7日体验】关卡&战力增长（每日累计R）（默认首日）](reports/4131.md)

  - [4132 【前7日体验】主线关卡漏斗（战斗开始）（每日累计R）](reports/4132.md)

  - [4134 【前7日体验】主线关卡进度（最后一关）（每日累计R）](reports/4134.md)

  - [4180 前7日每日付费路径（每天）](reports/4180.md)

  - [4599 【前7日体验】主线关卡通关率（用来说明关卡难度）（默认创角首日）（每日累计R）](reports/4599.md)

  - [4600 【前7日体验】每天战斗数量（每日累计R）](reports/4600.md)

  - [4870 【分R】创角后每天付费内容](reports/4870.md)

  - [4977 【前7日体验】每天战力增长情况（首日付费R）](reports/4977.md)

  - [5094 【分首日付费R】新增n日关卡推进](reports/5094.md)

  - [5792 新增战力观察（累充分层-含代币消耗）](reports/5792.md)

- **[英雄&阵容](https://ta-data.feiyu.com/#/panel/panel/41_1589_0)**

  - [5059 【英雄&阵容】英雄上阵率-去除2-6前-7日付费分层](reports/5059.md)

  - [5860 【英雄&阵容】各VIP英雄上阵率](reports/5860.md)

  - [5861 【英雄&阵容】VIP分层英雄上阵率](reports/5861.md)

  - [5865 【英雄&阵容】累计分层，最终阵容分布](reports/5865.md)

  - [6063 英雄人均最高星级-历史付费分层](reports/6063.md)

  - [6253 英雄人均最高星级-7日付费分层](reports/6253.md)

- **[流失](https://ta-data.feiyu.com/#/panel/panel/41_1475_0)**

  - [3934 首日流失最后行为序列](reports/3934.md)

- **[付费](https://ta-data.feiyu.com/#/panel/panel/41_1473_0)**

  - [3926 首充对应关卡位置](reports/3926.md)

  - [4180 前7日每日付费路径（每天）](reports/4180.md)

  - [5068 礼包类型购买情况-每日](reports/5068.md)

  - [5069 礼包购买情况-每日](reports/5069.md)

- **[激励广告](https://ta-data.feiyu.com/#/panel/panel/41_1471_0)**

  - [3923 激励广告](reports/3923.md)

- **[在线人数](https://ta-data.feiyu.com/#/panel/panel/41_1470_0)**

  - [3922 【不分服】当天实时在线人数（1min刷新）](reports/3922.md)

### 全渠道-下方了（项目空间）

- **[每日数据](https://ta-data.feiyu.com/#/panel/panel/41_2037_0)**

  - [3911 大盘数据（nb_open_ID）](reports/3911.md)

  - [5712 渠道DAU变化（openid）](reports/5712.md)

  - [5713 分渠道流水变化](reports/5713.md)

  - [5714 每日活跃nb_openid](reports/5714.md)

  - [5715 每日活跃角色](reports/5715.md)

  - [5716 每日新增角色](reports/5716.md)

  - [5717 每日流水](reports/5717.md)

  - [5718 新增（openid）](reports/5718.md)

  - [5719 每日新增首日付费角色](reports/5719.md)

  - [5720 每日用户贡献](reports/5720.md)

  - [5721 【历史累计】大盘数据（nb_open_ID）（汇总数据：默认展示全部渠道汇总数据）](reports/5721.md)

  - [5722 ARPU（角色）](reports/5722.md)

  - [5723 每日新增&活跃](reports/5723.md)

- **[大盘数据（按天统计）](https://ta-data.feiyu.com/#/panel/panel/41_2038_0)**

  - [3911 大盘数据（nb_open_ID）](reports/3911.md)

  - [3912 LTV（nb_open_ID）](reports/3912.md)

  - [3914 注册留存（nb_open_ID）](reports/3914.md)

  - [3915 存量付费用户留存（nb_open_id）new](reports/3915.md)

  - [4155 【分媒体】新增首日付费留存（nb_open_ID）](reports/4155.md)

  - [4156 新增首日付费留存（nb_open_ID）](reports/4156.md)

  - [5729 【openid】活跃留存](reports/5729.md)

- **[大盘数据（按周/月统计）](https://ta-data.feiyu.com/#/panel/panel/41_2039_0)**

  - [5730 【每周】大盘数据（nb_open_ID）（汇总数据：默认展示全部渠道汇总数据）](reports/5730.md)

  - [5731 【每月】大盘数据（nb_open_ID）（汇总数据：默认展示全部渠道汇总数据）](reports/5731.md)

  - [5732 渠道WAU变化（nb_openid）](reports/5732.md)

  - [5733 渠道MAU变化（nb_openid）](reports/5733.md)

  - [5734 媒体每周流水变化](reports/5734.md)

  - [5735 渠道每月流水变化](reports/5735.md)

  - [5736 渠道每月新增openid变化](reports/5736.md)

  - [5737 渠道每周新增openid变化](reports/5737.md)

  - [5738 周流水](reports/5738.md)

  - [5739 月流水](reports/5739.md)

  - [5740 每月日均DAU](reports/5740.md)

  - [5741 每周日均DAU](reports/5741.md)

  - [5742 【每月】【分充值渠道】大盘数据（nb_open_ID）（汇总数据：默认展示全部渠道汇总数据）](reports/5742.md)

- **[大盘数据（服务器）](https://ta-data.feiyu.com/#/panel/panel/41_2040_0)**

  - [3911 大盘数据（nb_open_ID）](reports/3911.md)

  - [5743 【分服】【滚服】大盘数据（nb_openid）](reports/5743.md)

- **[【全渠道】投放数据](https://ta-data.feiyu.com/#/panel/panel/41_2079_0)**

  - [3920 【分媒体&服务器】投放数据](reports/3920.md)

  - [4177 投放数据](reports/4177.md)

  - [4438 广告素材分析表（默认今日）](reports/4438.md)

  - [4447 【汇总】投放数据](reports/4447.md)

- **[【全渠道】激活登录](https://ta-data.feiyu.com/#/panel/panel/41_1464_0)**

  - [3917 激活登录](reports/3917.md)

  - [3918 新增前期关键行为转化（nb_open_id）](reports/3918.md)

  - [4649 【投放】主线关卡通关率（首日）](reports/4649.md)

- **[【全渠道】服务器生态](https://ta-data.feiyu.com/#/panel/panel/41_2098_0)**

  - [4151 【分是否滚服】服务器生态](reports/4151.md)

  - [5208 【汇总】服务器生态](reports/5208.md)

  - [5489 跨服分组情况](reports/5489.md)

  - [5544 服务器生态-辅助观察](reports/5544.md)

- **[【全渠道】合服生态](https://ta-data.feiyu.com/#/panel/panel/41_2097_0)**

  - [5489 跨服分组情况](reports/5489.md)

  - [5605 【合服】区服活跃情况](reports/5605.md)

  - [5633 【合服】合服流水（当前赛季划分）](reports/5633.md)

  - [5637 【合服-分合服ID】合服后每日数据](reports/5637.md)

  - [5638 【合服】合服后每日数据](reports/5638.md)

  - [5753 合服前后数据对比](reports/5753.md)

  - [5862 合服后7日付费项](reports/5862.md)

- **[【全渠道】留存](https://ta-data.feiyu.com/#/panel/panel/41_2181_0)**

  - [3914 注册留存（nb_open_ID）](reports/3914.md)

  - [3915 存量付费用户留存（nb_open_id）new](reports/3915.md)

  - [3916 【分首日付费R】新增首日付费留存（nb_open_ID）](reports/3916.md)

  - [3927 【分媒体】注册留存（nb_open_ID）](reports/3927.md)

  - [3928 【分媒体】存量付费用户留存（nb_open_id）new](reports/3928.md)

  - [4155 【分媒体】新增首日付费留存（nb_open_ID）](reports/4155.md)

  - [4156 新增首日付费留存（nb_open_ID）](reports/4156.md)

  - [4183 【分媒体】【分首日付费R】新增首日付费留存（nb_open_ID）](reports/4183.md)

- **[【全渠道】LTV](https://ta-data.feiyu.com/#/panel/panel/41_2182_0)**

  - [3912 LTV（nb_open_ID）](reports/3912.md)

  - [3913 【分媒体】LTV（nb_open_ID）](reports/3913.md)

  - [4534 【分媒体】【分首日付费R】LTV（nb_open_ID）](reports/4534.md)

  - [4539 【分媒体】【分首日付费R】LTV（角色）](reports/4539.md)

### 微小-下方了（项目空间）

- **[【微小】大盘数据](https://ta-data.feiyu.com/#/panel/panel/41_1462_0)**

  - [3911 大盘数据（nb_open_ID）](reports/3911.md)

  - [3919 【分媒体&服务器】大盘数据（nb_open_ID）](reports/3919.md)

  - [4149 【分媒体】大盘数据（nb_open_ID）](reports/4149.md)

- **[【微小】投放数据](https://ta-data.feiyu.com/#/panel/panel/41_1463_0)**

  - [3920 【分媒体&服务器】投放数据](reports/3920.md)

  - [4177 投放数据](reports/4177.md)

  - [4438 广告素材分析表（默认今日）](reports/4438.md)

  - [4447 【汇总】投放数据](reports/4447.md)

- **[【微小】LTV](https://ta-data.feiyu.com/#/panel/panel/41_1465_0)**

  - [3912 LTV（nb_open_ID）](reports/3912.md)

  - [3913 【分媒体】LTV（nb_open_ID）](reports/3913.md)

  - [4534 【分媒体】【分首日付费R】LTV（nb_open_ID）](reports/4534.md)

  - [4539 【分媒体】【分首日付费R】LTV（角色）](reports/4539.md)

- **[【微小】留存](https://ta-data.feiyu.com/#/panel/panel/41_1466_0)**

  - [3914 注册留存（nb_open_ID）](reports/3914.md)

  - [3915 存量付费用户留存（nb_open_id）new](reports/3915.md)

  - [3916 【分首日付费R】新增首日付费留存（nb_open_ID）](reports/3916.md)

  - [3927 【分媒体】注册留存（nb_open_ID）](reports/3927.md)

  - [3928 【分媒体】存量付费用户留存（nb_open_id）new](reports/3928.md)

  - [4155 【分媒体】新增首日付费留存（nb_open_ID）](reports/4155.md)

  - [4156 新增首日付费留存（nb_open_ID）](reports/4156.md)

  - [4183 【分媒体】【分首日付费R】新增首日付费留存（nb_open_ID）](reports/4183.md)

- **[【微小】激活登录](https://ta-data.feiyu.com/#/panel/panel/41_2043_0)**

  - [3917 激活登录](reports/3917.md)

  - [3918 新增前期关键行为转化（nb_open_id）](reports/3918.md)

  - [4649 【投放】主线关卡通关率（首日）](reports/4649.md)

- **[【微小】服务器生态](https://ta-data.feiyu.com/#/panel/panel/41_1540_0)**

  - [4151 【分是否滚服】服务器生态](reports/4151.md)

  - [5208 【汇总】服务器生态](reports/5208.md)

  - [5489 跨服分组情况](reports/5489.md)

  - [5544 服务器生态-辅助观察](reports/5544.md)

- **[【微小】合服生态](https://ta-data.feiyu.com/#/panel/panel/41_1982_0)**

  - [5489 跨服分组情况](reports/5489.md)

  - [5605 【合服】区服活跃情况](reports/5605.md)

  - [5633 【合服】合服流水（当前赛季划分）](reports/5633.md)

  - [5637 【合服-分合服ID】合服后每日数据](reports/5637.md)

  - [5638 【合服】合服后每日数据](reports/5638.md)

  - [5753 合服前后数据对比](reports/5753.md)

  - [5862 合服后7日付费项](reports/5862.md)

- **[微信小游戏一直播包](https://ta-data.feiyu.com/#/panel/panel/41_1978_0)**

  - [5533 【微信—直播app】大盘数据](reports/5533.md)

### App-下方了（项目空间）

- **[【App】大盘数据](https://ta-data.feiyu.com/#/panel/panel/41_2028_0)**

  - [3911 大盘数据（nb_open_ID）](reports/3911.md)

  - [3919 【分媒体&服务器】大盘数据（nb_open_ID）](reports/3919.md)

  - [4149 【分媒体】大盘数据（nb_open_ID）](reports/4149.md)

- **[【App】投放数据](https://ta-data.feiyu.com/#/panel/panel/41_2029_0)**

  - [3920 【分媒体&服务器】投放数据](reports/3920.md)

  - [4177 投放数据](reports/4177.md)

  - [4438 广告素材分析表（默认今日）](reports/4438.md)

  - [4447 【汇总】投放数据](reports/4447.md)

- **[【App】留存](https://ta-data.feiyu.com/#/panel/panel/41_2030_0)**

  - [3914 注册留存（nb_open_ID）](reports/3914.md)

  - [3915 存量付费用户留存（nb_open_id）new](reports/3915.md)

  - [3916 【分首日付费R】新增首日付费留存（nb_open_ID）](reports/3916.md)

  - [3927 【分媒体】注册留存（nb_open_ID）](reports/3927.md)

  - [3928 【分媒体】存量付费用户留存（nb_open_id）new](reports/3928.md)

  - [4155 【分媒体】新增首日付费留存（nb_open_ID）](reports/4155.md)

  - [4156 新增首日付费留存（nb_open_ID）](reports/4156.md)

  - [4183 【分媒体】【分首日付费R】新增首日付费留存（nb_open_ID）](reports/4183.md)

- **[【App】LTV](https://ta-data.feiyu.com/#/panel/panel/41_2031_0)**

  - [3912 LTV（nb_open_ID）](reports/3912.md)

  - [3913 【分媒体】LTV（nb_open_ID）](reports/3913.md)

  - [4534 【分媒体】【分首日付费R】LTV（nb_open_ID）](reports/4534.md)

  - [4539 【分媒体】【分首日付费R】LTV（角色）](reports/4539.md)

- **[【App】激活登录](https://ta-data.feiyu.com/#/panel/panel/41_2032_0)**

  - [3917 激活登录](reports/3917.md)

  - [3918 新增前期关键行为转化（nb_open_id）](reports/3918.md)

  - [4649 【投放】主线关卡通关率（首日）](reports/4649.md)

- **[【App】服务器生态](https://ta-data.feiyu.com/#/panel/panel/41_2033_0)**

  - [4151 【分是否滚服】服务器生态](reports/4151.md)

  - [5208 【汇总】服务器生态](reports/5208.md)

  - [5489 跨服分组情况](reports/5489.md)

  - [5544 服务器生态-辅助观察](reports/5544.md)

### 支付宝-下方了（项目空间）

- **[【支付宝】大盘数据](https://ta-data.feiyu.com/#/panel/panel/41_2150_0)**

  - [3911 大盘数据（nb_open_ID）](reports/3911.md)

  - [3919 【分媒体&服务器】大盘数据（nb_open_ID）](reports/3919.md)

  - [4149 【分媒体】大盘数据（nb_open_ID）](reports/4149.md)

- **[【支付宝】投放数据](https://ta-data.feiyu.com/#/panel/panel/41_2151_0)**

  - [3920 【分媒体&服务器】投放数据](reports/3920.md)

  - [4177 投放数据](reports/4177.md)

  - [4438 广告素材分析表（默认今日）](reports/4438.md)

  - [4447 【汇总】投放数据](reports/4447.md)

- **[【支付宝】LTV](https://ta-data.feiyu.com/#/panel/panel/41_2152_0)**

  - [3912 LTV（nb_open_ID）](reports/3912.md)

  - [3913 【分媒体】LTV（nb_open_ID）](reports/3913.md)

  - [4534 【分媒体】【分首日付费R】LTV（nb_open_ID）](reports/4534.md)

  - [4539 【分媒体】【分首日付费R】LTV（角色）](reports/4539.md)

- **[【支付宝】留存](https://ta-data.feiyu.com/#/panel/panel/41_2153_0)**

  - [3914 注册留存（nb_open_ID）](reports/3914.md)

  - [3915 存量付费用户留存（nb_open_id）new](reports/3915.md)

  - [3916 【分首日付费R】新增首日付费留存（nb_open_ID）](reports/3916.md)

  - [3927 【分媒体】注册留存（nb_open_ID）](reports/3927.md)

  - [3928 【分媒体】存量付费用户留存（nb_open_id）new](reports/3928.md)

  - [4155 【分媒体】新增首日付费留存（nb_open_ID）](reports/4155.md)

  - [4156 新增首日付费留存（nb_open_ID）](reports/4156.md)

  - [4183 【分媒体】【分首日付费R】新增首日付费留存（nb_open_ID）](reports/4183.md)

- **[【支付宝】激活登录](https://ta-data.feiyu.com/#/panel/panel/41_2154_0)**

  - [3917 激活登录](reports/3917.md)

  - [3918 新增前期关键行为转化（nb_open_id）](reports/3918.md)

  - [4649 【投放】主线关卡通关率（首日）](reports/4649.md)

- **[【支付宝】服务器生态](https://ta-data.feiyu.com/#/panel/panel/41_2155_0)**

  - [4151 【分是否滚服】服务器生态](reports/4151.md)

  - [5208 【汇总】服务器生态](reports/5208.md)

  - [5489 跨服分组情况](reports/5489.md)

  - [5544 服务器生态-辅助观察](reports/5544.md)

- **[【支付宝】合服生态](https://ta-data.feiyu.com/#/panel/panel/41_2156_0)**

  - [5489 跨服分组情况](reports/5489.md)

  - [5605 【合服】区服活跃情况](reports/5605.md)

  - [5633 【合服】合服流水（当前赛季划分）](reports/5633.md)

  - [5637 【合服-分合服ID】合服后每日数据](reports/5637.md)

  - [5638 【合服】合服后每日数据](reports/5638.md)

  - [5753 合服前后数据对比](reports/5753.md)

  - [5862 合服后7日付费项](reports/5862.md)

### 投放(App)-下方了（项目空间）

- **[【投放包】大盘数据](https://ta-data.feiyu.com/#/panel/panel/41_2053_0)**

  - [3911 大盘数据（nb_open_ID）](reports/3911.md)

  - [3919 【分媒体&服务器】大盘数据（nb_open_ID）](reports/3919.md)

  - [4149 【分媒体】大盘数据（nb_open_ID）](reports/4149.md)

- **[【投放包】投放数据](https://ta-data.feiyu.com/#/panel/panel/41_2054_0)**

  - [3920 【分媒体&服务器】投放数据](reports/3920.md)

  - [4177 投放数据](reports/4177.md)

  - [4438 广告素材分析表（默认今日）](reports/4438.md)

  - [4447 【汇总】投放数据](reports/4447.md)

- **[【投放包】留存](https://ta-data.feiyu.com/#/panel/panel/41_2055_0)**

  - [3914 注册留存（nb_open_ID）](reports/3914.md)

  - [3915 存量付费用户留存（nb_open_id）new](reports/3915.md)

  - [3916 【分首日付费R】新增首日付费留存（nb_open_ID）](reports/3916.md)

  - [3927 【分媒体】注册留存（nb_open_ID）](reports/3927.md)

  - [3928 【分媒体】存量付费用户留存（nb_open_id）new](reports/3928.md)

  - [4155 【分媒体】新增首日付费留存（nb_open_ID）](reports/4155.md)

  - [4156 新增首日付费留存（nb_open_ID）](reports/4156.md)

  - [4183 【分媒体】【分首日付费R】新增首日付费留存（nb_open_ID）](reports/4183.md)

- **[【投放包】LTV](https://ta-data.feiyu.com/#/panel/panel/41_2056_0)**

  - [3912 LTV（nb_open_ID）](reports/3912.md)

  - [3913 【分媒体】LTV（nb_open_ID）](reports/3913.md)

  - [4534 【分媒体】【分首日付费R】LTV（nb_open_ID）](reports/4534.md)

  - [4539 【分媒体】【分首日付费R】LTV（角色）](reports/4539.md)

- **[【投放包】激活登录](https://ta-data.feiyu.com/#/panel/panel/41_2057_0)**

  - [3917 激活登录](reports/3917.md)

  - [3918 新增前期关键行为转化（nb_open_id）](reports/3918.md)

  - [4649 【投放】主线关卡通关率（首日）](reports/4649.md)

- **[【投放包】服务器生态](https://ta-data.feiyu.com/#/panel/panel/41_2058_0)**

  - [4151 【分是否滚服】服务器生态](reports/4151.md)

  - [5208 【汇总】服务器生态](reports/5208.md)

  - [5489 跨服分组情况](reports/5489.md)

  - [5544 服务器生态-辅助观察](reports/5544.md)

### 抖小-下方了（项目空间）

- **[【抖小】大盘数据](https://ta-data.feiyu.com/#/panel/panel/41_2063_0)**

  - [3911 大盘数据（nb_open_ID）](reports/3911.md)

  - [3919 【分媒体&服务器】大盘数据（nb_open_ID）](reports/3919.md)

  - [4149 【分媒体】大盘数据（nb_open_ID）](reports/4149.md)

- **[【抖小】投放数据](https://ta-data.feiyu.com/#/panel/panel/41_2064_0)**

  - [3920 【分媒体&服务器】投放数据](reports/3920.md)

  - [4177 投放数据](reports/4177.md)

  - [4438 广告素材分析表（默认今日）](reports/4438.md)

  - [4447 【汇总】投放数据](reports/4447.md)

- **[【抖小】LTV](https://ta-data.feiyu.com/#/panel/panel/41_2065_0)**

  - [3912 LTV（nb_open_ID）](reports/3912.md)

  - [3913 【分媒体】LTV（nb_open_ID）](reports/3913.md)

  - [4534 【分媒体】【分首日付费R】LTV（nb_open_ID）](reports/4534.md)

  - [4539 【分媒体】【分首日付费R】LTV（角色）](reports/4539.md)

- **[【抖小】留存](https://ta-data.feiyu.com/#/panel/panel/41_2066_0)**

  - [3914 注册留存（nb_open_ID）](reports/3914.md)

  - [3915 存量付费用户留存（nb_open_id）new](reports/3915.md)

  - [3916 【分首日付费R】新增首日付费留存（nb_open_ID）](reports/3916.md)

  - [3927 【分媒体】注册留存（nb_open_ID）](reports/3927.md)

  - [3928 【分媒体】存量付费用户留存（nb_open_id）new](reports/3928.md)

  - [4155 【分媒体】新增首日付费留存（nb_open_ID）](reports/4155.md)

  - [4156 新增首日付费留存（nb_open_ID）](reports/4156.md)

  - [4183 【分媒体】【分首日付费R】新增首日付费留存（nb_open_ID）](reports/4183.md)

- **[【抖小】激活登录](https://ta-data.feiyu.com/#/panel/panel/41_2067_0)**

  - [3917 激活登录](reports/3917.md)

  - [3918 新增前期关键行为转化（nb_open_id）](reports/3918.md)

  - [4649 【投放】主线关卡通关率（首日）](reports/4649.md)

- **[【抖小】服务器生态](https://ta-data.feiyu.com/#/panel/panel/41_2062_0)**

  - [4151 【分是否滚服】服务器生态](reports/4151.md)

  - [5208 【汇总】服务器生态](reports/5208.md)

  - [5489 跨服分组情况](reports/5489.md)

  - [5544 服务器生态-辅助观察](reports/5544.md)

### 直播-下方了（项目空间）

- **[【直播】大盘数据](https://ta-data.feiyu.com/#/panel/panel/41_2050_0)**

  - [3911 大盘数据（nb_open_ID）](reports/3911.md)

  - [3919 【分媒体&服务器】大盘数据（nb_open_ID）](reports/3919.md)

  - [4149 【分媒体】大盘数据（nb_open_ID）](reports/4149.md)

- **[【直播】投放数据](https://ta-data.feiyu.com/#/panel/panel/41_2052_0)**

  - [3920 【分媒体&服务器】投放数据](reports/3920.md)

  - [4177 投放数据](reports/4177.md)

  - [4438 广告素材分析表（默认今日）](reports/4438.md)

  - [4447 【汇总】投放数据](reports/4447.md)

- **[【直播】LTV](https://ta-data.feiyu.com/#/panel/panel/41_2049_0)**

  - [3912 LTV（nb_open_ID）](reports/3912.md)

  - [3913 【分媒体】LTV（nb_open_ID）](reports/3913.md)

  - [4534 【分媒体】【分首日付费R】LTV（nb_open_ID）](reports/4534.md)

  - [4539 【分媒体】【分首日付费R】LTV（角色）](reports/4539.md)

- **[【直播】留存](https://ta-data.feiyu.com/#/panel/panel/41_2051_0)**

  - [3914 注册留存（nb_open_ID）](reports/3914.md)

  - [3915 存量付费用户留存（nb_open_id）new](reports/3915.md)

  - [3916 【分首日付费R】新增首日付费留存（nb_open_ID）](reports/3916.md)

  - [3927 【分媒体】注册留存（nb_open_ID）](reports/3927.md)

  - [3928 【分媒体】存量付费用户留存（nb_open_id）new](reports/3928.md)

  - [4155 【分媒体】新增首日付费留存（nb_open_ID）](reports/4155.md)

  - [4156 新增首日付费留存（nb_open_ID）](reports/4156.md)

  - [4183 【分媒体】【分首日付费R】新增首日付费留存（nb_open_ID）](reports/4183.md)

- **[【直播】激活登录](https://ta-data.feiyu.com/#/panel/panel/41_2048_0)**

  - [3917 激活登录](reports/3917.md)

  - [3918 新增前期关键行为转化（nb_open_id）](reports/3918.md)

  - [4649 【投放】主线关卡通关率（首日）](reports/4649.md)

- **[【直播】服务器生态](https://ta-data.feiyu.com/#/panel/panel/41_2047_0)**

  - [4151 【分是否滚服】服务器生态](reports/4151.md)

  - [5208 【汇总】服务器生态](reports/5208.md)

  - [5489 跨服分组情况](reports/5489.md)

  - [5544 服务器生态-辅助观察](reports/5544.md)

### 转端数据-下方了（项目空间）

- **[汇总数据](https://ta-data.feiyu.com/#/panel/panel/41_2104_0)**

  - [5940 【转端包-分包体】大盘数据（openid）](reports/5940.md)

  - [5941 【转端包-汇总】大盘数据（openid）](reports/5941.md)

- **[转端数据](https://ta-data.feiyu.com/#/panel/panel/41_2045_0)**

  - [5636 【转端包-字节】大盘数据（openid）](reports/5636.md)

  - [5709 【转端包-自然量】大盘数据（openid）](reports/5709.md)

  - [5751 【转端包】新增LTV](reports/5751.md)

  - [5752 【转端包】新增ROI](reports/5752.md)

  - [5774 【转端包】付费留存](reports/5774.md)


## 全部唯一报告索引

| ID | 名称 | 模型 | 原生配置 | SQL |
|---|---|---|---|---|

|[3911](reports/3911.md)|大盘数据（nb_open_ID）|SQL_IDE|[JSON](reports/3911.json)|[SQL](sql/3911.sql)|

|[3912](reports/3912.md)|LTV（nb_open_ID）|SQL_IDE|[JSON](reports/3912.json)|[SQL](sql/3912.sql)|

|[3913](reports/3913.md)|【分媒体】LTV（nb_open_ID）|SQL_IDE|[JSON](reports/3913.json)|[SQL](sql/3913.sql)|

|[3914](reports/3914.md)|注册留存（nb_open_ID）|SQL_IDE|[JSON](reports/3914.json)|[SQL](sql/3914.sql)|

|[3915](reports/3915.md)|存量付费用户留存（nb_open_id）new|SQL_IDE|[JSON](reports/3915.json)|[SQL](sql/3915.sql)|

|[3916](reports/3916.md)|【分首日付费R】新增首日付费留存（nb_open_ID）|SQL_IDE|[JSON](reports/3916.json)|[SQL](sql/3916.sql)|

|[3917](reports/3917.md)|激活登录|SQL_IDE|[JSON](reports/3917.json)|[SQL](sql/3917.sql)|

|[3918](reports/3918.md)|新增前期关键行为转化（nb_open_id）|SQL_IDE|[JSON](reports/3918.json)|[SQL](sql/3918.sql)|

|[3919](reports/3919.md)|【分媒体&服务器】大盘数据（nb_open_ID）|SQL_IDE|[JSON](reports/3919.json)|[SQL](sql/3919.sql)|

|[3920](reports/3920.md)|【分媒体&服务器】投放数据|SQL_IDE|[JSON](reports/3920.json)|[SQL](sql/3920.sql)|

|[3922](reports/3922.md)|【不分服】当天实时在线人数（1min刷新）|SQL_IDE|[JSON](reports/3922.json)|[SQL](sql/3922.sql)|

|[3923](reports/3923.md)|激励广告|SQL_IDE|[JSON](reports/3923.json)|[SQL](sql/3923.sql)|

|[3926](reports/3926.md)|首充对应关卡位置|SQL_IDE|[JSON](reports/3926.json)|[SQL](sql/3926.sql)|

|[3927](reports/3927.md)|【分媒体】注册留存（nb_open_ID）|SQL_IDE|[JSON](reports/3927.json)|[SQL](sql/3927.sql)|

|[3928](reports/3928.md)|【分媒体】存量付费用户留存（nb_open_id）new|SQL_IDE|[JSON](reports/3928.json)|[SQL](sql/3928.sql)|

|[3934](reports/3934.md)|首日流失最后行为序列|SQL_IDE|[JSON](reports/3934.json)|[SQL](sql/3934.sql)|

|[3936](reports/3936.md)|开始战斗|EVENT|[JSON](reports/3936.json)|—|

|[3953](reports/3953.md)|在线时长|SQL_IDE|[JSON](reports/3953.json)|[SQL](sql/3953.sql)|

|[4130](reports/4130.md)|【前7日体验】每天战力增长情况（累计付费R）|SQL_IDE|[JSON](reports/4130.json)|[SQL](sql/4130.sql)|

|[4131](reports/4131.md)|【前7日体验】关卡&战力增长（每日累计R）（默认首日）|SQL_IDE|[JSON](reports/4131.json)|[SQL](sql/4131.sql)|

|[4132](reports/4132.md)|【前7日体验】主线关卡漏斗（战斗开始）（每日累计R）|SQL_IDE|[JSON](reports/4132.json)|[SQL](sql/4132.sql)|

|[4134](reports/4134.md)|【前7日体验】主线关卡进度（最后一关）（每日累计R）|SQL_IDE|[JSON](reports/4134.json)|[SQL](sql/4134.sql)|

|[4136](reports/4136.md)|全服玩家信息|SQL_IDE|[JSON](reports/4136.json)|[SQL](sql/4136.sql)|

|[4149](reports/4149.md)|【分媒体】大盘数据（nb_open_ID）|SQL_IDE|[JSON](reports/4149.json)|[SQL](sql/4149.sql)|

|[4151](reports/4151.md)|【分是否滚服】服务器生态|EVENT|[JSON](reports/4151.json)|—|

|[4155](reports/4155.md)|【分媒体】新增首日付费留存（nb_open_ID）|SQL_IDE|[JSON](reports/4155.json)|[SQL](sql/4155.sql)|

|[4156](reports/4156.md)|新增首日付费留存（nb_open_ID）|SQL_IDE|[JSON](reports/4156.json)|[SQL](sql/4156.sql)|

|[4177](reports/4177.md)|投放数据|SQL_IDE|[JSON](reports/4177.json)|[SQL](sql/4177.sql)|

|[4180](reports/4180.md)|前7日每日付费路径（每天）|SQL_IDE|[JSON](reports/4180.json)|[SQL](sql/4180.sql)|

|[4183](reports/4183.md)|【分媒体】【分首日付费R】新增首日付费留存（nb_open_ID）|SQL_IDE|[JSON](reports/4183.json)|[SQL](sql/4183.sql)|

|[4438](reports/4438.md)|广告素材分析表（默认今日）|SQL_IDE|[JSON](reports/4438.json)|[SQL](sql/4438.sql)|

|[4447](reports/4447.md)|【汇总】投放数据|SQL_IDE|[JSON](reports/4447.json)|[SQL](sql/4447.sql)|

|[4534](reports/4534.md)|【分媒体】【分首日付费R】LTV（nb_open_ID）|SQL_IDE|[JSON](reports/4534.json)|[SQL](sql/4534.sql)|

|[4539](reports/4539.md)|【分媒体】【分首日付费R】LTV（角色）|SQL_IDE|[JSON](reports/4539.json)|[SQL](sql/4539.sql)|

|[4599](reports/4599.md)|【前7日体验】主线关卡通关率（用来说明关卡难度）（默认创角首日）（每日累计R）|SQL_IDE|[JSON](reports/4599.json)|[SQL](sql/4599.sql)|

|[4600](reports/4600.md)|【前7日体验】每天战斗数量（每日累计R）|SQL_IDE|[JSON](reports/4600.json)|[SQL](sql/4600.sql)|

|[4638](reports/4638.md)|【角色】大盘指标表（LTV&留存）|SQL_IDE|[JSON](reports/4638.json)|[SQL](sql/4638.sql)|

|[4639](reports/4639.md)|【角色】首日付费档位表现表（LTV&留存）|SQL_IDE|[JSON](reports/4639.json)|[SQL](sql/4639.sql)|

|[4640](reports/4640.md)|首日付费档位的“档位跃迁表”|SQL_IDE|[JSON](reports/4640.json)|[SQL](sql/4640.sql)|

|[4649](reports/4649.md)|【投放】主线关卡通关率（首日）|SQL_IDE|[JSON](reports/4649.json)|[SQL](sql/4649.sql)|

|[4774](reports/4774.md)|启动登录耗时明细|SQL_IDE|[JSON](reports/4774.json)|[SQL](sql/4774.sql)|

|[4779](reports/4779.md)|玩家战力变化原因|SQL_IDE|[JSON](reports/4779.json)|[SQL](sql/4779.sql)|

|[4790](reports/4790.md)|【分首日付费R】新增后N日在线时长|SQL_IDE|[JSON](reports/4790.json)|[SQL](sql/4790.sql)|

|[4824](reports/4824.md)|礼包购买情况-首日分析|EVENT|[JSON](reports/4824.json)|—|

|[4825](reports/4825.md)|礼包类型购买情况-首日分析|EVENT|[JSON](reports/4825.json)|—|

|[4870](reports/4870.md)|【分R】创角后每天付费内容|SQL_IDE|[JSON](reports/4870.json)|[SQL](sql/4870.sql)|

|[4977](reports/4977.md)|【前7日体验】每天战力增长情况（首日付费R）|SQL_IDE|[JSON](reports/4977.json)|[SQL](sql/4977.sql)|

|[4981](reports/4981.md)|新增留存（openid）|RETENTION|[JSON](reports/4981.json)|—|

|[4982](reports/4982.md)|新增LTV（openid）|RETENTION|[JSON](reports/4982.json)|—|

|[4983](reports/4983.md)|新增LTV（角色）|RETENTION|[JSON](reports/4983.json)|—|

|[4984](reports/4984.md)|新增留存（角色）|RETENTION|[JSON](reports/4984.json)|—|

|[4985](reports/4985.md)|付费留存（角色）|RETENTION|[JSON](reports/4985.json)|—|

|[4986](reports/4986.md)|付费留存（openid）|RETENTION|[JSON](reports/4986.json)|—|

|[5009](reports/5009.md)|付费渗透留存（openid）|RETENTION|[JSON](reports/5009.json)|—|

|[5010](reports/5010.md)|付费渗透留存（角色）|RETENTION|[JSON](reports/5010.json)|—|

|[5013](reports/5013.md)|每日ios支付占比-汇总|EVENT|[JSON](reports/5013.json)|—|

|[5014](reports/5014.md)|每日ios支付占比-分场景|EVENT|[JSON](reports/5014.json)|—|

|[5034](reports/5034.md)|首日关卡进度|EVENT|[JSON](reports/5034.json)|—|

|[5040](reports/5040.md)|新增LTV-分时段（角色）|RETENTION|[JSON](reports/5040.json)|—|

|[5041](reports/5041.md)|前7日关卡进度（创角）|EVENT|[JSON](reports/5041.json)|—|

|[5046](reports/5046.md)|新增后每日ARPPU（角色）-拆分付费分层|RETENTION|[JSON](reports/5046.json)|—|

|[5047](reports/5047.md)|流水增长（角色）-拆分付费分层|RETENTION|[JSON](reports/5047.json)|—|

|[5059](reports/5059.md)|【英雄&阵容】英雄上阵率-去除2-6前-7日付费分层|SQL_IDE|[JSON](reports/5059.json)|[SQL](sql/5059.sql)|

|[5062](reports/5062.md)|新增后每日活跃付费率（角色）-拆分付费分层|RETENTION|[JSON](reports/5062.json)|—|

|[5068](reports/5068.md)|礼包类型购买情况-每日|EVENT|[JSON](reports/5068.json)|—|

|[5069](reports/5069.md)|礼包购买情况-每日|EVENT|[JSON](reports/5069.json)|—|

|[5094](reports/5094.md)|【分首日付费R】新增n日关卡推进|SQL_IDE|[JSON](reports/5094.json)|[SQL](sql/5094.sql)|

|[5097](reports/5097.md)|新增后累计付费率（角色）-拆分付费分层|RETENTION|[JSON](reports/5097.json)|—|

|[5107](reports/5107.md)|礼包购买情况（含代币支付）-首日分析|EVENT|[JSON](reports/5107.json)|—|

|[5108](reports/5108.md)|【分首日付费R】新增n日关卡推进-后续是否付费|SQL_IDE|[JSON](reports/5108.json)|[SQL](sql/5108.sql)|

|[5112](reports/5112.md)|【分首日付费R】新增n日人均剩余资源|SQL_IDE|[JSON](reports/5112.json)|[SQL](sql/5112.sql)|

|[5127](reports/5127.md)|【分首日付费R】新增n日关卡推进-是否持续付费|SQL_IDE|[JSON](reports/5127.json)|[SQL](sql/5127.sql)|

|[5165](reports/5165.md)|礼包类型购买情况（含代币支付）-首日分析|EVENT|[JSON](reports/5165.json)|—|

|[5191](reports/5191.md)|前7日任务进度（创角）|EVENT|[JSON](reports/5191.json)|—|

|[5203](reports/5203.md)|基础运营数据|EVENT|[JSON](reports/5203.json)|—|

|[5205](reports/5205.md)|第N日流失关卡分布|SQL_IDE|[JSON](reports/5205.json)|[SQL](sql/5205.sql)|

|[5208](reports/5208.md)|【汇总】服务器生态|EVENT|[JSON](reports/5208.json)|—|

|[5238](reports/5238.md)|关卡渗透|SQL_IDE|[JSON](reports/5238.json)|[SQL](sql/5238.sql)|

|[5240](reports/5240.md)|外挂治理|SQL_IDE|[JSON](reports/5240.json)|[SQL](sql/5240.sql)|

|[5244](reports/5244.md)|关卡调整监控|EVENT|[JSON](reports/5244.json)|—|

|[5252](reports/5252.md)|关卡停留留存分析|SQL_IDE|[JSON](reports/5252.json)|[SQL](sql/5252.sql)|

|[5261](reports/5261.md)|大超R流失监控|SQL_IDE|[JSON](reports/5261.json)|[SQL](sql/5261.sql)|

|[5263](reports/5263.md)|消耗数据|SQL_IDE|[JSON](reports/5263.json)|[SQL](sql/5263.sql)|

|[5264](reports/5264.md)|【月度查询用】【分包体】每日流水构成|SQL_IDE|[JSON](reports/5264.json)|[SQL](sql/5264.sql)|

|[5265](reports/5265.md)|《下方了》投放数据监控（全）|SQL_IDE|[JSON](reports/5265.json)|[SQL](sql/5265.sql)|

|[5266](reports/5266.md)|媒体付费频次观察|SQL_IDE|[JSON](reports/5266.json)|[SQL](sql/5266.sql)|

|[5267](reports/5267.md)|《下方了》投放数据监控（分媒体）|SQL_IDE|[JSON](reports/5267.json)|[SQL](sql/5267.sql)|

|[5269](reports/5269.md)|媒体玩家付费序列观察|SQL_IDE|[JSON](reports/5269.json)|[SQL](sql/5269.sql)|

|[5271](reports/5271.md)|【引力消耗+数数付费】分包体ROI|SQL_IDE|[JSON](reports/5271.json)|[SQL](sql/5271.sql)|

|[5272](reports/5272.md)|【引力消耗+数数付费】分包体&媒体ROI|SQL_IDE|[JSON](reports/5272.json)|[SQL](sql/5272.sql)|

|[5274](reports/5274.md)|【注册留存】分包体|SQL_IDE|[JSON](reports/5274.json)|[SQL](sql/5274.sql)|

|[5275](reports/5275.md)|【付费留存】分包体|SQL_IDE|[JSON](reports/5275.json)|[SQL](sql/5275.sql)|

|[5290](reports/5290.md)|单价付费情况-首日分析|EVENT|[JSON](reports/5290.json)|—|

|[5292](reports/5292.md)|新增玩家累计付费金额（角色）|RETENTION|[JSON](reports/5292.json)|—|

|[5293](reports/5293.md)|新增玩家累计付费次数（角色）|RETENTION|[JSON](reports/5293.json)|—|

|[5326](reports/5326.md)|【引力】分媒体平台|SQL_IDE|[JSON](reports/5326.json)|[SQL](sql/5326.sql)|

|[5327](reports/5327.md)|【引力】分媒体平台&投手|SQL_IDE|[JSON](reports/5327.json)|[SQL](sql/5327.sql)|

|[5328](reports/5328.md)|【引力】分媒体平台&投手&广告主账号ID|SQL_IDE|[JSON](reports/5328.json)|[SQL](sql/5328.sql)|

|[5329](reports/5329.md)|【引力】分媒体平台_再归因|SQL_IDE|[JSON](reports/5329.json)|[SQL](sql/5329.sql)|

|[5330](reports/5330.md)|【引力】分媒体平台&投手_再归因|SQL_IDE|[JSON](reports/5330.json)|[SQL](sql/5330.sql)|

|[5331](reports/5331.md)|【引力】分媒体平台&投手&广告主账号ID_再归因|SQL_IDE|[JSON](reports/5331.json)|[SQL](sql/5331.sql)|

|[5387](reports/5387.md)|活动基础数据（筛选完整参与玩家）|SQL_IDE|[JSON](reports/5387.json)|[SQL](sql/5387.sql)|

|[5391](reports/5391.md)|活动礼包购买|SQL_IDE|[JSON](reports/5391.json)|[SQL](sql/5391.sql)|

|[5392](reports/5392.md)|活动付费分层|SQL_IDE|[JSON](reports/5392.json)|[SQL](sql/5392.sql)|

|[5414](reports/5414.md)|活动兑换商店购买|SQL_IDE|[JSON](reports/5414.json)|[SQL](sql/5414.sql)|

|[5427](reports/5427.md)|活动货币获取情况|SQL_IDE|[JSON](reports/5427.json)|[SQL](sql/5427.sql)|

|[5429](reports/5429.md)|新增后N日人均付费|RETENTION|[JSON](reports/5429.json)|—|

|[5430](reports/5430.md)|卡池基本数据|SQL_IDE|[JSON](reports/5430.json)|[SQL](sql/5430.sql)|

|[5431](reports/5431.md)|闹诡金矿基础数据-分天|SQL_IDE|[JSON](reports/5431.json)|[SQL](sql/5431.sql)|

|[5432](reports/5432.md)|闹诡金矿基础数据-汇总|SQL_IDE|[JSON](reports/5432.json)|[SQL](sql/5432.sql)|

|[5484](reports/5484.md)|道具监控|SQL_IDE|[JSON](reports/5484.json)|[SQL](sql/5484.sql)|

|[5485](reports/5485.md)|英雄监控|SQL_IDE|[JSON](reports/5485.json)|[SQL](sql/5485.sql)|

|[5486](reports/5486.md)|战力监控|SQL_IDE|[JSON](reports/5486.json)|[SQL](sql/5486.sql)|

|[5489](reports/5489.md)|跨服分组情况|SQL_IDE|[JSON](reports/5489.json)|[SQL](sql/5489.sql)|

|[5531](reports/5531.md)|玩家新增战力构成|SQL_IDE|[JSON](reports/5531.json)|[SQL](sql/5531.sql)|

|[5533](reports/5533.md)|【微信—直播app】大盘数据|SQL_IDE|[JSON](reports/5533.json)|[SQL](sql/5533.sql)|

|[5544](reports/5544.md)|服务器生态-辅助观察|SQL_IDE|[JSON](reports/5544.json)|[SQL](sql/5544.sql)|

|[5600](reports/5600.md)|卡池付费分层|SQL_IDE|[JSON](reports/5600.json)|[SQL](sql/5600.sql)|

|[5601](reports/5601.md)|卡池礼包购买|SQL_IDE|[JSON](reports/5601.json)|[SQL](sql/5601.sql)|

|[5605](reports/5605.md)|【合服】区服活跃情况|SQL_IDE|[JSON](reports/5605.json)|[SQL](sql/5605.sql)|

|[5633](reports/5633.md)|【合服】合服流水（当前赛季划分）|EVENT|[JSON](reports/5633.json)|—|

|[5636](reports/5636.md)|【转端包-字节】大盘数据（openid）|SQL_IDE|[JSON](reports/5636.json)|[SQL](sql/5636.sql)|

|[5637](reports/5637.md)|【合服-分合服ID】合服后每日数据|EVENT|[JSON](reports/5637.json)|—|

|[5638](reports/5638.md)|【合服】合服后每日数据|EVENT|[JSON](reports/5638.json)|—|

|[5665](reports/5665.md)|VIP流失预警（2000+）|SQL_IDE|[JSON](reports/5665.json)|[SQL](sql/5665.sql)|

|[5667](reports/5667.md)|【VIP】【分R】流失规模|SQL_IDE|[JSON](reports/5667.json)|[SQL](sql/5667.sql)|

|[5669](reports/5669.md)|【VIP】流失名单（累充2000+）|SQL_IDE|[JSON](reports/5669.json)|[SQL](sql/5669.sql)|

|[5670](reports/5670.md)|【VIP】【分赛季】流失规模|SQL_IDE|[JSON](reports/5670.json)|[SQL](sql/5670.sql)|

|[5695](reports/5695.md)|付费项LTV贡献（小类）|SQL_IDE|[JSON](reports/5695.json)|[SQL](sql/5695.sql)|

|[5696](reports/5696.md)|付费项LTV贡献（含未成熟）|SQL_IDE|[JSON](reports/5696.json)|[SQL](sql/5696.sql)|

|[5709](reports/5709.md)|【转端包-自然量】大盘数据（openid）|SQL_IDE|[JSON](reports/5709.json)|[SQL](sql/5709.sql)|

|[5712](reports/5712.md)|渠道DAU变化（openid）|EVENT|[JSON](reports/5712.json)|—|

|[5713](reports/5713.md)|分渠道流水变化|EVENT|[JSON](reports/5713.json)|—|

|[5714](reports/5714.md)|每日活跃nb_openid|EVENT|[JSON](reports/5714.json)|—|

|[5715](reports/5715.md)|每日活跃角色|EVENT|[JSON](reports/5715.json)|—|

|[5716](reports/5716.md)|每日新增角色|EVENT|[JSON](reports/5716.json)|—|

|[5717](reports/5717.md)|每日流水|EVENT|[JSON](reports/5717.json)|—|

|[5718](reports/5718.md)|新增（openid）|SQL_IDE|[JSON](reports/5718.json)|[SQL](sql/5718.sql)|

|[5719](reports/5719.md)|每日新增首日付费角色|EVENT|[JSON](reports/5719.json)|—|

|[5720](reports/5720.md)|每日用户贡献|SQL_IDE|[JSON](reports/5720.json)|[SQL](sql/5720.sql)|

|[5721](reports/5721.md)|【历史累计】大盘数据（nb_open_ID）（汇总数据：默认展示全部渠道汇总数据）|SQL_IDE|[JSON](reports/5721.json)|[SQL](sql/5721.sql)|

|[5722](reports/5722.md)|ARPU（角色）|EVENT|[JSON](reports/5722.json)|—|

|[5723](reports/5723.md)|每日新增&活跃|EVENT|[JSON](reports/5723.json)|—|

|[5729](reports/5729.md)|【openid】活跃留存|SQL_IDE|[JSON](reports/5729.json)|[SQL](sql/5729.sql)|

|[5730](reports/5730.md)|【每周】大盘数据（nb_open_ID）（汇总数据：默认展示全部渠道汇总数据）|SQL_IDE|[JSON](reports/5730.json)|[SQL](sql/5730.sql)|

|[5731](reports/5731.md)|【每月】大盘数据（nb_open_ID）（汇总数据：默认展示全部渠道汇总数据）|SQL_IDE|[JSON](reports/5731.json)|[SQL](sql/5731.sql)|

|[5732](reports/5732.md)|渠道WAU变化（nb_openid）|EVENT|[JSON](reports/5732.json)|—|

|[5733](reports/5733.md)|渠道MAU变化（nb_openid）|EVENT|[JSON](reports/5733.json)|—|

|[5734](reports/5734.md)|媒体每周流水变化|EVENT|[JSON](reports/5734.json)|—|

|[5735](reports/5735.md)|渠道每月流水变化|EVENT|[JSON](reports/5735.json)|—|

|[5736](reports/5736.md)|渠道每月新增openid变化|SQL_IDE|[JSON](reports/5736.json)|[SQL](sql/5736.sql)|

|[5737](reports/5737.md)|渠道每周新增openid变化|SQL_IDE|[JSON](reports/5737.json)|[SQL](sql/5737.sql)|

|[5738](reports/5738.md)|周流水|EVENT|[JSON](reports/5738.json)|—|

|[5739](reports/5739.md)|月流水|EVENT|[JSON](reports/5739.json)|—|

|[5740](reports/5740.md)|每月日均DAU|SQL_IDE|[JSON](reports/5740.json)|[SQL](sql/5740.sql)|

|[5741](reports/5741.md)|每周日均DAU|SQL_IDE|[JSON](reports/5741.json)|[SQL](sql/5741.sql)|

|[5742](reports/5742.md)|【每月】【分充值渠道】大盘数据（nb_open_ID）（汇总数据：默认展示全部渠道汇总数据）|SQL_IDE|[JSON](reports/5742.json)|[SQL](sql/5742.sql)|

|[5743](reports/5743.md)|【分服】【滚服】大盘数据（nb_openid）|SQL_IDE|[JSON](reports/5743.json)|[SQL](sql/5743.sql)|

|[5745](reports/5745.md)|服务器生态（角色维度）（滚服标签次日生效）|EVENT|[JSON](reports/5745.json)|—|

|[5746](reports/5746.md)|【今日实时】服务器生态（角色维度）|EVENT|[JSON](reports/5746.json)|—|

|[5747](reports/5747.md)|激活登录(1)|SQL_IDE|[JSON](reports/5747.json)|[SQL](sql/5747.sql)|

|[5748](reports/5748.md)|【openid】首次登录—战斗—付费转化|SQL_IDE|[JSON](reports/5748.json)|[SQL](sql/5748.sql)|

|[5749](reports/5749.md)|新增前期关键行为转化（nb_open_id）(1)|SQL_IDE|[JSON](reports/5749.json)|[SQL](sql/5749.sql)|

|[5751](reports/5751.md)|【转端包】新增LTV|SQL_IDE|[JSON](reports/5751.json)|[SQL](sql/5751.sql)|

|[5752](reports/5752.md)|【转端包】新增ROI|SQL_IDE|[JSON](reports/5752.json)|[SQL](sql/5752.sql)|

|[5753](reports/5753.md)|合服前后数据对比|SQL_IDE|[JSON](reports/5753.json)|[SQL](sql/5753.sql)|

|[5774](reports/5774.md)|【转端包】付费留存|SQL_IDE|[JSON](reports/5774.json)|[SQL](sql/5774.sql)|

|[5792](reports/5792.md)|新增战力观察（累充分层-含代币消耗）|SQL_IDE|[JSON](reports/5792.json)|[SQL](sql/5792.sql)|

|[5795](reports/5795.md)|关卡停留|SQL_IDE|[JSON](reports/5795.json)|[SQL](sql/5795.sql)|

|[5804](reports/5804.md)|战力异常监测（需要再人工确认一下）|SQL_IDE|[JSON](reports/5804.json)|[SQL](sql/5804.sql)|

|[5830](reports/5830.md)|活动基础数据（分开启天数对比）|SQL_IDE|[JSON](reports/5830.json)|[SQL](sql/5830.sql)|

|[5853](reports/5853.md)|活动基础数据-夏日海滩|SQL_IDE|[JSON](reports/5853.json)|[SQL](sql/5853.sql)|

|[5854](reports/5854.md)|礼包付费-夏日海滩|SQL_IDE|[JSON](reports/5854.json)|[SQL](sql/5854.sql)|

|[5855](reports/5855.md)|钻石存量变化|EVENT|[JSON](reports/5855.json)|—|

|[5856](reports/5856.md)|商店购买-夏日海滩|SQL_IDE|[JSON](reports/5856.json)|[SQL](sql/5856.sql)|

|[5857](reports/5857.md)|夏日海滩人均充值、钻石消耗-分海星获取|SQL_IDE|[JSON](reports/5857.json)|[SQL](sql/5857.sql)|

|[5858](reports/5858.md)|红皮获取资源情况-夏日海滩|SQL_IDE|[JSON](reports/5858.json)|[SQL](sql/5858.sql)|

|[5859](reports/5859.md)|抽奖概率-夏日海滩|SQL_IDE|[JSON](reports/5859.json)|[SQL](sql/5859.sql)|

|[5860](reports/5860.md)|【英雄&阵容】各VIP英雄上阵率|SQL_IDE|[JSON](reports/5860.json)|[SQL](sql/5860.sql)|

|[5861](reports/5861.md)|【英雄&阵容】VIP分层英雄上阵率|SQL_IDE|[JSON](reports/5861.json)|[SQL](sql/5861.sql)|

|[5862](reports/5862.md)|合服后7日付费项|SQL_IDE|[JSON](reports/5862.json)|[SQL](sql/5862.sql)|

|[5865](reports/5865.md)|【英雄&阵容】累计分层，最终阵容分布|SQL_IDE|[JSON](reports/5865.json)|[SQL](sql/5865.sql)|

|[5940](reports/5940.md)|【转端包-分包体】大盘数据（openid）|SQL_IDE|[JSON](reports/5940.json)|[SQL](sql/5940.sql)|

|[5941](reports/5941.md)|【转端包-汇总】大盘数据（openid）|SQL_IDE|[JSON](reports/5941.json)|[SQL](sql/5941.sql)|

|[5942](reports/5942.md)|钻石商店购买-夏日海滩|SQL_IDE|[JSON](reports/5942.json)|[SQL](sql/5942.sql)|

|[6043](reports/6043.md)| 付费路径观察 |SQL_IDE|[JSON](reports/6043.json)|[SQL](sql/6043.sql)|

|[6063](reports/6063.md)|英雄人均最高星级-历史付费分层|SQL_IDE|[JSON](reports/6063.json)|[SQL](sql/6063.sql)|

|[6079](reports/6079.md)|双战令基础数据（筛选完整参与玩家）|SQL_IDE|[JSON](reports/6079.json)|[SQL](sql/6079.sql)|

|[6080](reports/6080.md)|双战令英雄星级分布付费率|SQL_IDE|[JSON](reports/6080.json)|[SQL](sql/6080.sql)|

|[6082](reports/6082.md)|双战令拆分养成、VIP等级（筛选完整参与玩家）|SQL_IDE|[JSON](reports/6082.json)|[SQL](sql/6082.sql)|

|[6118](reports/6118.md)|活动基础数据-万圣节活动|SQL_IDE|[JSON](reports/6118.json)|[SQL](sql/6118.sql)|

|[6119](reports/6119.md)|礼包付费-万圣节活动|SQL_IDE|[JSON](reports/6119.json)|[SQL](sql/6119.sql)|

|[6120](reports/6120.md)|【查询】玩家每天充值金额|EVENT|[JSON](reports/6120.json)|—|

|[6144](reports/6144.md)|活动兑换商店购买（万圣节活动）|SQL_IDE|[JSON](reports/6144.json)|[SQL](sql/6144.sql)|

|[6145](reports/6145.md)|活动货币获取情况（万圣节活动）|SQL_IDE|[JSON](reports/6145.json)|[SQL](sql/6145.sql)|

|[6181](reports/6181.md)|关卡伤害异常监测|SQL_IDE|[JSON](reports/6181.json)|[SQL](sql/6181.sql)|

|[6248](reports/6248.md)|SLG整体表现|SQL_IDE|[JSON](reports/6248.json)|[SQL](sql/6248.sql)|

|[6251](reports/6251.md)|SLG礼包购买|SQL_IDE|[JSON](reports/6251.json)|[SQL](sql/6251.sql)|

|[6253](reports/6253.md)|英雄人均最高星级-7日付费分层|SQL_IDE|[JSON](reports/6253.json)|[SQL](sql/6253.sql)|

|[6255](reports/6255.md)|SLG留存表现|SQL_IDE|[JSON](reports/6255.json)|[SQL](sql/6255.sql)|

|[6256](reports/6256.md)|SLG回访率（按VIP等级）|SQL_IDE|[JSON](reports/6256.json)|[SQL](sql/6256.sql)|

|[6258](reports/6258.md)|付费留存分析|SQL_IDE|[JSON](reports/6258.json)|[SQL](sql/6258.sql)|

|[6299](reports/6299.md)|SLG整体表现-拆分合服|SQL_IDE|[JSON](reports/6299.json)|[SQL](sql/6299.sql)|

|[6303](reports/6303.md)|SLG回访率（按VIP等级）-拆分合服|SQL_IDE|[JSON](reports/6303.json)|[SQL](sql/6303.sql)|

|[6307](reports/6307.md)|SLG第二批826–1040服付费对比（剔除指定小类及关服日）|SQL_IDE|[JSON](reports/6307.json)|[SQL](sql/6307.sql)|


## 重建与边界

本目录是可重建的仓库知识快照，不是生产入口。脚本只读采集文件并生成归档，不登录数数、不启停小时报、不推送消息。看板ID仅用侧栏实见href结合空间/名称匹配，歧义保留未确定；线上链接优先用相同href和名称对应的真实点击后URL，未采到时保留侧栏href，不推测路由后缀。原生导出中的ID或notes不得替代该映射。

在仓库根目录执行：

```powershell
python scripts/build-ta-dashboard-audit.py
# 从本机新采集文件重建本次快照：
python scripts/build-ta-dashboard-audit.py --input-dir <采集目录>
```

凭据式字段如被发现会删除/脱敏，具体路径记于source/redactions.json；无删除时记录0。全部配置包括notes保留，说明文字仅作历史配置证据。SQL参数保持原样；本次未将历史日期或未执行查询标为验证通过。
