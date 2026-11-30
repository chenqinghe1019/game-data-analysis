# 别推我的塔（数数 51）看板配置归档 · 2026-11-30

**仅配置核查，未执行SQL复算，也未修改线上。** 已保留原生空间filter，UI默认与部分依赖需补充；标签、虚拟属性、公共指标定义和权限以独立采证为准。

唯一报表 51 份，其中SQL 33 份；模型统计：`{'SQL_IDE': 33, 'RETENTION': 9, 'EVENT': 9}`。

[统计逻辑解读](INTERPRETATION.md) · [筛选补充](FILTERS.md) · [依赖核查](DEPENDENCIES.md) · [机器清单](inventory.json) · [原生导出（含notes）](source/native-export.json) · [侧栏实见证据](source/sidebar.json) · [完整看板配置](source/dashboard-configurations.json) · [敏感内容扫描记录](source/redactions.json)

## 空间 → 看板 → 报表

[点击后URL与UI默认筛选证据](source/ui-board-filters.json)

[个人文件夹实见证据](source/private-folders.json)

### reserved_default（个人容器）

- **[补偿统计11.18](https://ta-data.feiyu.com/#/panel/panel/51_2241_0)**

  - [6300 主线补偿名单](reports/6300.md)

  - [6301 战令领取情况](reports/6301.md)

### 空间-服务器生态（个人容器）

- **[【全渠道】服务器生态](https://ta-data.feiyu.com/#/panel/panel/51_2233_0)**

  - [6250 【汇总】服务器生态](reports/6250.md)

### 客服空间（项目空间）

- **[全服玩家信息](https://ta-data.feiyu.com/#/panel/panel/51_2223_0)**

  - [6210 全服玩家信息](reports/6210.md)

### 数据播报（项目空间）

- **[小时报](https://ta-data.feiyu.com/#/panel/panel/51_2221_0)**

  - [6203 每日累计指标](reports/6203.md)

  - [6208 【分媒体】每日累计指标](reports/6208.md)

### 新增分析（项目空间）

- **[新增分析-7日付费（角色）](https://ta-data.feiyu.com/#/panel/panel/51_2226_0)**

  - [6189 付费项LTV贡献（礼包类型）](reports/6189.md)

  - [6190 付费项LTV贡献（含未成熟）](reports/6190.md)

  - [6220 礼包购买情况-首日分析](reports/6220.md)

  - [6221 礼包类型购买情况-首日分析](reports/6221.md)

  - [6224 单价付费情况-首日分析](reports/6224.md)

  - [6231 礼包购买情况（含代金券购买）-首日分析](reports/6231.md)

  - [6232 礼包类型购买情况（含代金券购买）-首日分析](reports/6232.md)

- **[新增分析-7日增长（角色）](https://ta-data.feiyu.com/#/panel/panel/51_2227_0)**

  - [6225 新增后每日ARPPU（角色）-拆分付费分层](reports/6225.md)

  - [6226 流水增长（角色）-拆分付费分层](reports/6226.md)

  - [6227 新增后每日活跃付费率（角色）-拆分付费分层](reports/6227.md)

  - [6229 新增后累计付费率（角色）-拆分付费分层](reports/6229.md)

- **[新增分析-留存LTV（角色）](https://ta-data.feiyu.com/#/panel/panel/51_2225_0)**

  - [6216 新增LTV（角色）](reports/6216.md)

  - [6217 新增留存（角色）](reports/6217.md)

  - [6218 付费留存（角色）](reports/6218.md)

  - [6219 新增LTV-分时段（角色）](reports/6219.md)

  - [6228 付费渗透留存（角色）](reports/6228.md)

### 激活登录（项目空间）

- **[激活登录](https://ta-data.feiyu.com/#/panel/panel/51_1972_0)**

  - [6252 【首次激活】激活登录（客户端设备维度）](reports/6252.md)

### 别推我的塔（项目空间）

- **[新增首日体验](https://ta-data.feiyu.com/#/panel/panel/51_2083_0)**

  - [5852 新增前期主线关卡转化（账号维度）](reports/5852.md)

  - [6302 新增前期主线关卡转化（账号维度）- 增加新人特惠购买率](reports/6302.md)

- **[大盘数据](https://ta-data.feiyu.com/#/panel/panel/51_2080_0)**

  - [5846 大盘数据（nb_open_ID）](reports/5846.md)

  - [6205 【分媒体】大盘数据（nb_open_ID）](reports/6205.md)

- **[投放数据](https://ta-data.feiyu.com/#/panel/panel/51_2088_0)**

  - [6198 投放数据](reports/6198.md)

  - [6260 【分媒体&服务器】投放数据](reports/6260.md)

  - [6261 【汇总】投放数据](reports/6261.md)

  - [6262 广告素材分析表（默认今日）](reports/6262.md)

- **[留存](https://ta-data.feiyu.com/#/panel/panel/51_2081_0)**

  - [5847 注册留存（nb_open_ID）](reports/5847.md)

  - [5848 付费留存](reports/5848.md)

  - [5849 新增首日付费留存（账号维度）](reports/5849.md)

  - [6200 【分媒体】注册留存（nb_open_ID）](reports/6200.md)

  - [6201 【分媒体】付费留存](reports/6201.md)

  - [6202 【分媒体】新增首日付费留存（账号维度）](reports/6202.md)

  - [6294 【分首日付费R】新增首日付费留存](reports/6294.md)

  - [6295 【分媒体】【分首日付费R】新增首日付费留存](reports/6295.md)

- **[LTV](https://ta-data.feiyu.com/#/panel/panel/51_2082_0)**

  - [5850 LTV](reports/5850.md)

  - [6199 【分媒体】LTV](reports/6199.md)

  - [6349 【分媒体分首日R】LTV](reports/6349.md)

- **[在线时长](https://ta-data.feiyu.com/#/panel/panel/51_1984_0)**

  - [5562 在线时长](reports/5562.md)

  - [5563 流失玩家不同时长分布](reports/5563.md)

- **[服务器](https://ta-data.feiyu.com/#/panel/panel/51_2234_0)**

  - [6250 【汇总】服务器生态](reports/6250.md)

  - [6317 【滚服】服务器生态](reports/6317.md)

- **[付费](https://ta-data.feiyu.com/#/panel/panel/51_2235_0)**

  - [6263 首充对应关卡位置](reports/6263.md)

  - [6264 前7日每日付费路径（每天）](reports/6264.md)

  - [6265 礼包类型购买情况-每日](reports/6265.md)

  - [6266 礼包购买情况-每日](reports/6266.md)

- **[投放24h参考](https://ta-data.feiyu.com/#/panel/panel/51_2242_0)**

  - [6308 投放观察 - 24h ARPPU](reports/6308.md)

  - [6309 投放24h观察 - 玩家明细](reports/6309.md)


## 全部唯一报告索引

| ID | 名称 | 模型 | 原生配置 | SQL |
|---|---|---|---|---|

|[5562](reports/5562.md)|在线时长|SQL_IDE|[JSON](reports/5562.json)|[SQL](sql/5562.sql)|

|[5563](reports/5563.md)|流失玩家不同时长分布|SQL_IDE|[JSON](reports/5563.json)|[SQL](sql/5563.sql)|

|[5846](reports/5846.md)|大盘数据（nb_open_ID）|SQL_IDE|[JSON](reports/5846.json)|[SQL](sql/5846.sql)|

|[5847](reports/5847.md)|注册留存（nb_open_ID）|SQL_IDE|[JSON](reports/5847.json)|[SQL](sql/5847.sql)|

|[5848](reports/5848.md)|付费留存|SQL_IDE|[JSON](reports/5848.json)|[SQL](sql/5848.sql)|

|[5849](reports/5849.md)|新增首日付费留存（账号维度）|SQL_IDE|[JSON](reports/5849.json)|[SQL](sql/5849.sql)|

|[5850](reports/5850.md)|LTV|SQL_IDE|[JSON](reports/5850.json)|[SQL](sql/5850.sql)|

|[5852](reports/5852.md)|新增前期主线关卡转化（账号维度）|SQL_IDE|[JSON](reports/5852.json)|[SQL](sql/5852.sql)|

|[6189](reports/6189.md)|付费项LTV贡献（礼包类型）|SQL_IDE|[JSON](reports/6189.json)|[SQL](sql/6189.sql)|

|[6190](reports/6190.md)|付费项LTV贡献（含未成熟）|SQL_IDE|[JSON](reports/6190.json)|[SQL](sql/6190.sql)|

|[6198](reports/6198.md)|投放数据|SQL_IDE|[JSON](reports/6198.json)|[SQL](sql/6198.sql)|

|[6199](reports/6199.md)|【分媒体】LTV|SQL_IDE|[JSON](reports/6199.json)|[SQL](sql/6199.sql)|

|[6200](reports/6200.md)|【分媒体】注册留存（nb_open_ID）|SQL_IDE|[JSON](reports/6200.json)|[SQL](sql/6200.sql)|

|[6201](reports/6201.md)|【分媒体】付费留存|SQL_IDE|[JSON](reports/6201.json)|[SQL](sql/6201.sql)|

|[6202](reports/6202.md)|【分媒体】新增首日付费留存（账号维度）|SQL_IDE|[JSON](reports/6202.json)|[SQL](sql/6202.sql)|

|[6203](reports/6203.md)|每日累计指标|SQL_IDE|[JSON](reports/6203.json)|[SQL](sql/6203.sql)|

|[6205](reports/6205.md)|【分媒体】大盘数据（nb_open_ID）|SQL_IDE|[JSON](reports/6205.json)|[SQL](sql/6205.sql)|

|[6208](reports/6208.md)|【分媒体】每日累计指标|SQL_IDE|[JSON](reports/6208.json)|[SQL](sql/6208.sql)|

|[6210](reports/6210.md)|全服玩家信息|SQL_IDE|[JSON](reports/6210.json)|[SQL](sql/6210.sql)|

|[6216](reports/6216.md)|新增LTV（角色）|RETENTION|[JSON](reports/6216.json)|—|

|[6217](reports/6217.md)|新增留存（角色）|RETENTION|[JSON](reports/6217.json)|—|

|[6218](reports/6218.md)|付费留存（角色）|RETENTION|[JSON](reports/6218.json)|—|

|[6219](reports/6219.md)|新增LTV-分时段（角色）|RETENTION|[JSON](reports/6219.json)|—|

|[6220](reports/6220.md)|礼包购买情况-首日分析|EVENT|[JSON](reports/6220.json)|—|

|[6221](reports/6221.md)|礼包类型购买情况-首日分析|EVENT|[JSON](reports/6221.json)|—|

|[6224](reports/6224.md)|单价付费情况-首日分析|EVENT|[JSON](reports/6224.json)|—|

|[6225](reports/6225.md)|新增后每日ARPPU（角色）-拆分付费分层|RETENTION|[JSON](reports/6225.json)|—|

|[6226](reports/6226.md)|流水增长（角色）-拆分付费分层|RETENTION|[JSON](reports/6226.json)|—|

|[6227](reports/6227.md)|新增后每日活跃付费率（角色）-拆分付费分层|RETENTION|[JSON](reports/6227.json)|—|

|[6228](reports/6228.md)|付费渗透留存（角色）|RETENTION|[JSON](reports/6228.json)|—|

|[6229](reports/6229.md)|新增后累计付费率（角色）-拆分付费分层|RETENTION|[JSON](reports/6229.json)|—|

|[6231](reports/6231.md)|礼包购买情况（含代金券购买）-首日分析|EVENT|[JSON](reports/6231.json)|—|

|[6232](reports/6232.md)|礼包类型购买情况（含代金券购买）-首日分析|EVENT|[JSON](reports/6232.json)|—|

|[6250](reports/6250.md)|【汇总】服务器生态|EVENT|[JSON](reports/6250.json)|—|

|[6252](reports/6252.md)|【首次激活】激活登录（客户端设备维度）|SQL_IDE|[JSON](reports/6252.json)|[SQL](sql/6252.sql)|

|[6260](reports/6260.md)|【分媒体&服务器】投放数据|SQL_IDE|[JSON](reports/6260.json)|[SQL](sql/6260.sql)|

|[6261](reports/6261.md)|【汇总】投放数据|SQL_IDE|[JSON](reports/6261.json)|[SQL](sql/6261.sql)|

|[6262](reports/6262.md)|广告素材分析表（默认今日）|SQL_IDE|[JSON](reports/6262.json)|[SQL](sql/6262.sql)|

|[6263](reports/6263.md)|首充对应关卡位置|SQL_IDE|[JSON](reports/6263.json)|[SQL](sql/6263.sql)|

|[6264](reports/6264.md)|前7日每日付费路径（每天）|SQL_IDE|[JSON](reports/6264.json)|[SQL](sql/6264.sql)|

|[6265](reports/6265.md)|礼包类型购买情况-每日|EVENT|[JSON](reports/6265.json)|—|

|[6266](reports/6266.md)|礼包购买情况-每日|EVENT|[JSON](reports/6266.json)|—|

|[6294](reports/6294.md)|【分首日付费R】新增首日付费留存|SQL_IDE|[JSON](reports/6294.json)|[SQL](sql/6294.sql)|

|[6295](reports/6295.md)|【分媒体】【分首日付费R】新增首日付费留存|SQL_IDE|[JSON](reports/6295.json)|[SQL](sql/6295.sql)|

|[6300](reports/6300.md)|主线补偿名单|SQL_IDE|[JSON](reports/6300.json)|[SQL](sql/6300.sql)|

|[6301](reports/6301.md)|战令领取情况|SQL_IDE|[JSON](reports/6301.json)|[SQL](sql/6301.sql)|

|[6302](reports/6302.md)|新增前期主线关卡转化（账号维度）- 增加新人特惠购买率|SQL_IDE|[JSON](reports/6302.json)|[SQL](sql/6302.sql)|

|[6308](reports/6308.md)|投放观察 - 24h ARPPU|SQL_IDE|[JSON](reports/6308.json)|[SQL](sql/6308.sql)|

|[6309](reports/6309.md)|投放24h观察 - 玩家明细|SQL_IDE|[JSON](reports/6309.json)|[SQL](sql/6309.sql)|

|[6317](reports/6317.md)|【滚服】服务器生态|EVENT|[JSON](reports/6317.json)|—|

|[6349](reports/6349.md)|【分媒体分首日R】LTV|SQL_IDE|[JSON](reports/6349.json)|[SQL](sql/6349.sql)|


## 重建与边界

本目录是可重建的仓库知识快照，不是生产入口。脚本只读采集文件并生成归档，不登录数数、不启停小时报、不推送消息。看板ID仅用侧栏实见href结合空间/名称匹配，歧义保留未确定；线上链接优先用相同href和名称对应的真实点击后URL，未采到时保留侧栏href，不推测路由后缀。原生导出中的ID或notes不得替代该映射。

在仓库根目录执行：

```powershell
python scripts/build-ta-dashboard-audit.py
# 从本机新采集文件重建本次快照：
python scripts/build-ta-dashboard-audit.py --input-dir <采集目录>
```

凭据式字段如被发现会删除/脱敏，具体路径记于source/redactions.json；无删除时记录0。全部配置包括notes保留，说明文字仅作历史配置证据。SQL参数保持原样；本次未将历史日期或未执行查询标为验证通过。
