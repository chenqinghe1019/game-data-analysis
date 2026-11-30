# 下方了：空间与看板筛选核查

采集日期：2026-11-30（UTC+8）。仅记录当前账号可见配置；未改动条件、未重新计算验证作用范围。

## 如何合并解读

- 空间页面条件：原生导出的 `sharedSpaces[].filter`，完整原文见下表与源文件。
- 看板全局默认：下表为页面直接可见文本。仅在出现“全局默认筛选”及“取消默认”时记录为默认；空值表示本次未观察到，不能推导为任意账号均无条件。
- 看板探索输入：`businessFilter` 与下表页面输入分别保留。`不限`、空选择与 `lackValue=true` 不能擅自翻译成某个业务范围。
- 报表内部：SQL 中显式 WHERE、动态参数宏，或原生 `openQuery` 的事件/全局/自定义筛选。应与上述两层分别核对；本轮未捕获最终提交查询，不能宣称空间条件已自动进入每一个SQL分支。
- 页面标题先于筛选加载：有报表页面等任一预期报表链接出现后再读取DOM；没有可见报表链接的页面保留加载不确定性。

## 空间页面筛选（原生原文）

### 支付宝-考试

```json
{
  "junctionKind": "and",
  "taFilters": [
    {
      "calcuSymbol": "C00",
      "clusterFilter": false,
      "clusterTagFilter": false,
      "columnDesc": "渠道名称_渠道ID",
      "columnName": "channel_id@channel_name",
      "columnType": "varchar",
      "csvSize": 0,
      "filterType": "SIMPLE",
      "ftv": [
        "支付宝小游戏"
      ],
      "hasDeleted": false,
      "hasHide": false,
      "hasUpperCase": false,
      "isPreset": false,
      "lackValue": false,
      "ruleType": 0,
      "selectType": "string",
      "specifiedClusterDate": "2026-11-03",
      "subTableType": "vprop_dict",
      "tableType": "0",
      "tagFilter": false,
      "timeRelative": "",
      "userFilter": false
    }
  ]
}
```

### 新增分析

```json
null
```

### VIP-用户运营

```json
null
```

### 活动统计

```json
null
```

### 数据监控-ROI数据

```json
null
```

### 数据监控与预估

```json
null
```

### 外挂治理

```json
null
```

### 平台政策指标监控

```json
null
```

### 客服空间

```json
null
```

### 游戏行为

```json
null
```

### 全渠道-下方了

```json
null
```

### 微小-下方了

```json
{
  "junctionKind": "and",
  "taFilters": [
    {
      "calcuSymbol": "C00",
      "clusterFilter": false,
      "clusterTagFilter": false,
      "columnDesc": "渠道分类_渠道ID",
      "columnName": "channel_id@channel_type",
      "columnType": "varchar",
      "csvSize": 0,
      "filterType": "SIMPLE",
      "ftv": [
        "微信小游戏"
      ],
      "hasDeleted": false,
      "hasHide": false,
      "hasUpperCase": false,
      "isPreset": false,
      "lackValue": false,
      "ruleType": 0,
      "selectType": "string",
      "specifiedClusterDate": "2026-09-15",
      "subTableType": "vprop_dict",
      "tableType": "0",
      "tagFilter": false,
      "timeRelative": "",
      "userFilter": false
    }
  ]
}
```

### App-下方了

```json
{
  "junctionKind": "and",
  "taFilters": [
    {
      "calcuSymbol": "C00",
      "clusterFilter": false,
      "clusterTagFilter": false,
      "columnDesc": "渠道分类_渠道ID",
      "columnName": "channel_id@channel_type",
      "columnType": "varchar",
      "csvSize": 0,
      "filterType": "SIMPLE",
      "ftv": [
        "官方Android渠道",
        "官方Apple渠道"
      ],
      "hasDeleted": false,
      "hasHide": false,
      "hasUpperCase": false,
      "isPreset": false,
      "lackValue": false,
      "ruleType": 0,
      "selectType": "string",
      "specifiedClusterDate": "2026-09-09",
      "subTableType": "vprop_dict",
      "tableType": "0",
      "tagFilter": false,
      "timeRelative": "",
      "userFilter": false
    },
    {
      "calcuSymbol": "C00",
      "clusterFilter": false,
      "clusterTagFilter": false,
      "columnDesc": "渠道名称_渠道ID",
      "columnName": "channel_id@channel_name",
      "columnType": "varchar",
      "csvSize": 0,
      "filterType": "SIMPLE",
      "ftv": [],
      "hasDeleted": false,
      "hasHide": false,
      "hasUpperCase": false,
      "isPreset": false,
      "lackValue": true,
      "ruleType": 0,
      "selectType": "string",
      "specifiedClusterDate": "2026-09-17",
      "subTableType": "vprop_dict",
      "tableType": "0",
      "tagFilter": false,
      "timeRelative": "",
      "userFilter": false
    }
  ]
}
```

### 支付宝-下方了

```json
{
  "junctionKind": "and",
  "taFilters": [
    {
      "calcuSymbol": "C00",
      "clusterFilter": false,
      "clusterTagFilter": false,
      "columnDesc": "渠道名称_渠道ID",
      "columnName": "channel_id@channel_name",
      "columnType": "varchar",
      "csvSize": 0,
      "filterType": "SIMPLE",
      "ftv": [
        "支付宝小游戏"
      ],
      "hasDeleted": false,
      "hasHide": false,
      "hasUpperCase": false,
      "isPreset": false,
      "lackValue": false,
      "ruleType": 0,
      "selectType": "string",
      "specifiedClusterDate": "2026-10-28",
      "subTableType": "vprop_dict",
      "tableType": "0",
      "tagFilter": false,
      "timeRelative": "",
      "userFilter": false
    }
  ]
}
```

### 投放(App)-下方了

```json
{
  "junctionKind": "and",
  "taFilters": [
    {
      "calcuSymbol": "C00",
      "clusterFilter": false,
      "clusterTagFilter": false,
      "columnDesc": "渠道名称_渠道ID",
      "columnName": "channel_id@channel_name",
      "columnType": "varchar",
      "csvSize": 0,
      "filterType": "SIMPLE",
      "ftv": [
        "信息流投流安卓包3",
        "信息流投流安卓包1",
        "信息流投流安卓包2"
      ],
      "hasDeleted": false,
      "hasHide": false,
      "hasUpperCase": false,
      "isPreset": false,
      "lackValue": false,
      "ruleType": 0,
      "selectType": "string",
      "specifiedClusterDate": "2026-09-20",
      "subTableType": "vprop_dict",
      "tableType": "0",
      "tagFilter": false,
      "timeRelative": "",
      "userFilter": false
    }
  ]
}
```

### 抖小-下方了

```json
{
  "junctionKind": "and",
  "taFilters": [
    {
      "calcuSymbol": "C00",
      "clusterFilter": false,
      "clusterTagFilter": false,
      "columnDesc": "渠道分类_渠道ID",
      "columnName": "channel_id@channel_type",
      "columnType": "varchar",
      "csvSize": 0,
      "filterType": "SIMPLE",
      "ftv": [
        "抖音小游戏"
      ],
      "hasDeleted": false,
      "hasHide": false,
      "hasUpperCase": false,
      "isPreset": false,
      "lackValue": false,
      "ruleType": 0,
      "selectType": "string",
      "specifiedClusterDate": "2026-09-18",
      "subTableType": "vprop_dict",
      "tableType": "0",
      "tagFilter": false,
      "timeRelative": "",
      "userFilter": false
    }
  ]
}
```

### 直播-下方了

```json
{
  "junctionKind": "and",
  "taFilters": [
    {
      "calcuSymbol": "C00",
      "clusterFilter": false,
      "clusterTagFilter": false,
      "columnDesc": "渠道名称_渠道ID",
      "columnName": "channel_id@channel_name",
      "columnType": "varchar",
      "csvSize": 0,
      "filterType": "SIMPLE",
      "ftv": [
        "抖音直播投放包",
        "主播直播体验包"
      ],
      "hasDeleted": false,
      "hasHide": false,
      "hasUpperCase": false,
      "isPreset": false,
      "lackValue": false,
      "ruleType": 0,
      "selectType": "string",
      "specifiedClusterDate": "2026-09-17",
      "subTableType": "vprop_dict",
      "tableType": "0",
      "tagFilter": false,
      "timeRelative": "",
      "userFilter": false
    }
  ]
}
```

### 转端数据-下方了

```json
null
```

## 全部可见看板的页面筛选

| 看板 | 全局默认原文 | 探索项和当前显示值 | 加载证据 |
|---|---|---|---|
| [服务器生态](https://ta-data.feiyu.com/#/panel/panel/41_2041_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [新增（激活—>登录—>关键行为](https://ta-data.feiyu.com/#/panel/panel/41_2042_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【微小】每日数据](https://ta-data.feiyu.com/#/panel/panel/41_1461_0) | 未观察到 | 未观察到 | heading only; absence unverified |
| [在线时长](https://ta-data.feiyu.com/#/panel/panel/41_1474_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [战斗](https://ta-data.feiyu.com/#/panel/panel/41_1481_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [首日后承接问题](https://ta-data.feiyu.com/#/panel/panel/41_1727_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [夏日海滩（支付宝）](https://ta-data.feiyu.com/#/panel/panel/41_2261_0) | 全局默认筛选<br>渠道名称_渠道ID等于支付宝小游戏<br>清空<br>取消默认 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [林仕杰需求](https://ta-data.feiyu.com/#/panel/panel/41_2000_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [投放付费调控观察](https://ta-data.feiyu.com/#/panel/panel/41_1932_0) | 未观察到 | 媒体平台<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [新增分析-首日体验](https://ta-data.feiyu.com/#/panel/panel/41_1850_0) | 全局默认筛选<br>内充用户v2不属于分群<br>清空<br>取消默认 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [新增分析-基础数据](https://ta-data.feiyu.com/#/panel/panel/41_1902_0) | 全局默认筛选<br>且<br>内充用户v2不属于分群媒体平台等于bytedance<br>清空<br>取消默认 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [新增分析-流失定位（角色）](https://ta-data.feiyu.com/#/panel/panel/41_1903_0) | 全局默认筛选<br>且<br>内充用户v2不属于分群媒体平台等于bytedance<br>清空<br>取消默认 | 媒体平台<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [新增分析-前7日推进（角色）](https://ta-data.feiyu.com/#/panel/panel/41_1877_0) | 全局默认筛选<br>内充用户v2不属于分群<br>清空<br>取消默认 | 媒体平台<br>不限<br>渠道名称_渠道ID<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [新增分析-留存LTV（openid）](https://ta-data.feiyu.com/#/panel/panel/41_1781_0) | 全局默认筛选<br>内充用户v2不属于分群<br>清空<br>取消默认 | 渠道名称_渠道ID<br>不限<br>媒体平台<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [新增分析-7日游戏进度（角色）](https://ta-data.feiyu.com/#/panel/panel/41_1841_0) | 全局默认筛选<br>且<br>内充用户v2不属于分群媒体平台等于bytedance<br>清空<br>取消默认 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [下方了（进游转化观察）](https://ta-data.feiyu.com/#/panel/panel/41_1773_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [考试数据](https://ta-data.feiyu.com/#/panel/panel/41_2178_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>支付宝小游戏<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [新增分析-留存LTV（角色）](https://ta-data.feiyu.com/#/panel/panel/41_1838_0) | 全局默认筛选<br>内充用户v2不属于分群<br>清空<br>取消默认 | 渠道名称_渠道ID<br>不限<br>媒体平台<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [新增分析-7日付费（角色）](https://ta-data.feiyu.com/#/panel/panel/41_1853_0) | 全局默认筛选<br>内充用户v2不属于分群<br>清空<br>取消默认 | 媒体平台<br>不限<br>创角时间<br>不限<br>玩家首次激活渠道名称<br>微信小游戏<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [新增分析-7日增长（角色）](https://ta-data.feiyu.com/#/panel/panel/41_1854_0) | 未观察到 | 媒体平台<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [VIP流失预警](https://ta-data.feiyu.com/#/panel/panel/41_2025_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [VIP已流失](https://ta-data.feiyu.com/#/panel/panel/41_2027_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [全服玩家充值信息](https://ta-data.feiyu.com/#/panel/panel/41_2187_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [S3进入增长](https://ta-data.feiyu.com/#/panel/panel/41_2264_0) | 未观察到 | 未观察到 | heading only; absence unverified |
| [SLG活跃付费](https://ta-data.feiyu.com/#/panel/panel/41_2232_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [活动看板（模板）](https://ta-data.feiyu.com/#/panel/panel/41_1894_0) | 全局默认筛选<br>内充用户v2不属于分群<br>清空<br>取消默认 | 渠道名称_渠道ID<br>微信小游戏<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [卡池看板（模板）](https://ta-data.feiyu.com/#/panel/panel/41_1958_0) | 全局默认筛选<br>内充用户v2不属于分群<br>清空<br>取消默认 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [万圣节活动](https://ta-data.feiyu.com/#/panel/panel/41_2186_0) | 全局默认筛选<br>内充用户v2不属于分群<br>清空<br>取消默认 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [夏日海滩](https://ta-data.feiyu.com/#/panel/panel/41_2084_0) | 全局默认筛选<br>内充用户v2不属于分群<br>清空<br>取消默认 | 服务器id<br>大于等于<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [闹诡金矿](https://ta-data.feiyu.com/#/panel/panel/41_1959_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [押镖](https://ta-data.feiyu.com/#/panel/panel/41_2076_0) | 未观察到 | 未观察到 | heading only; absence unverified |
| [双战令](https://ta-data.feiyu.com/#/panel/panel/41_2164_0) | 全局默认筛选<br>内充用户v2不属于分群<br>清空<br>取消默认 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [引力ROI报表](https://ta-data.feiyu.com/#/panel/panel/41_1942_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [数据监控+roi](https://ta-data.feiyu.com/#/panel/panel/41_1931_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [外挂治理V1](https://ta-data.feiyu.com/#/panel/panel/41_1916_0) | 全局默认筛选<br>内充用户v2不属于分群<br>清空<br>取消默认 | 账户ID<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [微小IOS流水占比监控](https://ta-data.feiyu.com/#/panel/panel/41_1842_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [全服玩家信息](https://ta-data.feiyu.com/#/panel/panel/41_1534_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [大R流失风险监控（测试）](https://ta-data.feiyu.com/#/panel/panel/41_1929_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [资源监控](https://ta-data.feiyu.com/#/panel/panel/41_1968_0) | 全局默认筛选<br>内充用户v2不属于分群<br>清空<br>取消默认 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [关卡调整监控](https://ta-data.feiyu.com/#/panel/panel/41_1917_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [前7日游戏体验](https://ta-data.feiyu.com/#/panel/panel/41_1533_0) | 全局默认筛选<br>内充用户v2不属于分群<br>清空<br>取消默认 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [英雄&阵容](https://ta-data.feiyu.com/#/panel/panel/41_1589_0) | 全局默认筛选<br>内充用户v2不属于分群<br>清空<br>取消默认 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [流失](https://ta-data.feiyu.com/#/panel/panel/41_1475_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [付费](https://ta-data.feiyu.com/#/panel/panel/41_1473_0) | 未观察到 | 首日付费分层（创角）<br>不限<br>渠道名称_渠道ID<br>微信小游戏<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [激励广告](https://ta-data.feiyu.com/#/panel/panel/41_1471_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [在线人数](https://ta-data.feiyu.com/#/panel/panel/41_1470_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [每日数据](https://ta-data.feiyu.com/#/panel/panel/41_2037_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [大盘数据（按天统计）](https://ta-data.feiyu.com/#/panel/panel/41_2038_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [大盘数据（按周/月统计）](https://ta-data.feiyu.com/#/panel/panel/41_2039_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [大盘数据（服务器）](https://ta-data.feiyu.com/#/panel/panel/41_2040_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【全渠道】投放数据](https://ta-data.feiyu.com/#/panel/panel/41_2079_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【全渠道】激活登录](https://ta-data.feiyu.com/#/panel/panel/41_1464_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【全渠道】服务器生态](https://ta-data.feiyu.com/#/panel/panel/41_2098_0) | 未观察到 | 媒体平台<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【全渠道】合服生态](https://ta-data.feiyu.com/#/panel/panel/41_2097_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【全渠道】留存](https://ta-data.feiyu.com/#/panel/panel/41_2181_0) | 未观察到 | 媒体平台<br>不限<br>激活系统<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【全渠道】LTV](https://ta-data.feiyu.com/#/panel/panel/41_2182_0) | 未观察到 | 激活系统<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【微小】大盘数据](https://ta-data.feiyu.com/#/panel/panel/41_1462_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>微信小游戏<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【微小】投放数据](https://ta-data.feiyu.com/#/panel/panel/41_1463_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>微信小游戏<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【微小】LTV](https://ta-data.feiyu.com/#/panel/panel/41_1465_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>微信小游戏<br>激活系统<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【微小】留存](https://ta-data.feiyu.com/#/panel/panel/41_1466_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>微信小游戏<br>媒体平台<br>不限<br>激活系统<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【微小】激活登录](https://ta-data.feiyu.com/#/panel/panel/41_2043_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>微信小游戏<br>媒体平台<br>bytedance<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【微小】服务器生态](https://ta-data.feiyu.com/#/panel/panel/41_1540_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>微信小游戏<br>媒体平台<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【微小】合服生态](https://ta-data.feiyu.com/#/panel/panel/41_1982_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>微信小游戏<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [微信小游戏一直播包](https://ta-data.feiyu.com/#/panel/panel/41_1978_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>微信小游戏<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【App】大盘数据](https://ta-data.feiyu.com/#/panel/panel/41_2028_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>官方Android渠道<br>官方Apple渠道<br>空间<br>渠道名称_渠道ID<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【App】投放数据](https://ta-data.feiyu.com/#/panel/panel/41_2029_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>官方Android渠道<br>官方Apple渠道<br>空间<br>渠道名称_渠道ID<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【App】留存](https://ta-data.feiyu.com/#/panel/panel/41_2030_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>官方Android渠道<br>官方Apple渠道<br>空间<br>渠道名称_渠道ID<br>不限<br>媒体平台<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【App】LTV](https://ta-data.feiyu.com/#/panel/panel/41_2031_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>官方Android渠道<br>官方Apple渠道<br>空间<br>渠道名称_渠道ID<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【App】激活登录](https://ta-data.feiyu.com/#/panel/panel/41_2032_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>官方Android渠道<br>官方Apple渠道<br>空间<br>渠道名称_渠道ID<br>不限<br>媒体平台<br>bytedance<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【App】服务器生态](https://ta-data.feiyu.com/#/panel/panel/41_2033_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>官方Android渠道<br>官方Apple渠道<br>空间<br>渠道名称_渠道ID<br>不限<br>媒体平台<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【支付宝】大盘数据](https://ta-data.feiyu.com/#/panel/panel/41_2150_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>支付宝小游戏<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【支付宝】投放数据](https://ta-data.feiyu.com/#/panel/panel/41_2151_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>支付宝小游戏<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【支付宝】LTV](https://ta-data.feiyu.com/#/panel/panel/41_2152_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>支付宝小游戏<br>激活系统<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【支付宝】留存](https://ta-data.feiyu.com/#/panel/panel/41_2153_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>支付宝小游戏<br>媒体平台<br>不限<br>激活系统<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【支付宝】激活登录](https://ta-data.feiyu.com/#/panel/panel/41_2154_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>支付宝小游戏<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【支付宝】服务器生态](https://ta-data.feiyu.com/#/panel/panel/41_2155_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>支付宝小游戏<br>媒体平台<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【支付宝】合服生态](https://ta-data.feiyu.com/#/panel/panel/41_2156_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>支付宝小游戏<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【投放包】大盘数据](https://ta-data.feiyu.com/#/panel/panel/41_2053_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>信息流投流安卓包3<br>信息流投流安卓包1<br>信息流投流安卓包2<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【投放包】投放数据](https://ta-data.feiyu.com/#/panel/panel/41_2054_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>信息流投流安卓包3<br>信息流投流安卓包1<br>信息流投流安卓包2<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【投放包】留存](https://ta-data.feiyu.com/#/panel/panel/41_2055_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>信息流投流安卓包3<br>信息流投流安卓包1<br>信息流投流安卓包2<br>媒体平台<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【投放包】LTV](https://ta-data.feiyu.com/#/panel/panel/41_2056_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>信息流投流安卓包3<br>信息流投流安卓包1<br>信息流投流安卓包2<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【投放包】激活登录](https://ta-data.feiyu.com/#/panel/panel/41_2057_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>信息流投流安卓包3<br>信息流投流安卓包1<br>信息流投流安卓包2<br>媒体平台<br>bytedance<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【投放包】服务器生态](https://ta-data.feiyu.com/#/panel/panel/41_2058_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>信息流投流安卓包3<br>信息流投流安卓包1<br>信息流投流安卓包2<br>媒体平台<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【抖小】大盘数据](https://ta-data.feiyu.com/#/panel/panel/41_2063_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>抖音小游戏<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【抖小】投放数据](https://ta-data.feiyu.com/#/panel/panel/41_2064_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>抖音小游戏<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【抖小】LTV](https://ta-data.feiyu.com/#/panel/panel/41_2065_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>抖音小游戏<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【抖小】留存](https://ta-data.feiyu.com/#/panel/panel/41_2066_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>抖音小游戏<br>媒体平台<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【抖小】激活登录](https://ta-data.feiyu.com/#/panel/panel/41_2067_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>抖音小游戏<br>媒体平台<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【抖小】服务器生态](https://ta-data.feiyu.com/#/panel/panel/41_2062_0) | 未观察到 | 空间<br>渠道分类_渠道ID<br>抖音小游戏<br>媒体平台<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【直播】大盘数据](https://ta-data.feiyu.com/#/panel/panel/41_2050_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>抖音直播投放包<br>主播直播体验包<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【直播】投放数据](https://ta-data.feiyu.com/#/panel/panel/41_2052_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>抖音直播投放包<br>主播直播体验包<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【直播】LTV](https://ta-data.feiyu.com/#/panel/panel/41_2049_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>抖音直播投放包<br>主播直播体验包<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【直播】留存](https://ta-data.feiyu.com/#/panel/panel/41_2051_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>抖音直播投放包<br>主播直播体验包<br>媒体平台<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【直播】激活登录](https://ta-data.feiyu.com/#/panel/panel/41_2048_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>抖音直播投放包<br>主播直播体验包<br>媒体平台<br>bytedance<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【直播】服务器生态](https://ta-data.feiyu.com/#/panel/panel/41_2047_0) | 未观察到 | 空间<br>渠道名称_渠道ID<br>抖音直播投放包<br>主播直播体验包<br>媒体平台<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [汇总数据](https://ta-data.feiyu.com/#/panel/panel/41_2104_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [转端数据](https://ta-data.feiyu.com/#/panel/panel/41_2045_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |

## 页面异常及覆盖边界

- 可见看板 97 张；观察到明确全局默认 18 张。
- 无报表卡片可作等待依据的页面：【微小】每日数据、S3进入增长、押镖
- 错误仅为浏览时已显示的配置提示；未等待所有结果或逐报排除所有运行错误。
- 权限仅限当前账号可见范围；未审计全部成员权限、隐藏资产、已删除资产或其他账号私人资产。

[逐页证据](source/ui-board-filters.json) · [完整空间配置](source/native-export.json) · [可见个人文件夹](source/private-folders.json)
