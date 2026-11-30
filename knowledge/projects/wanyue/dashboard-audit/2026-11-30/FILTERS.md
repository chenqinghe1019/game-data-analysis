# 弯月勇者：空间与看板筛选核查

采集日期：2026-11-30（UTC+8）。仅记录当前账号可见配置；未改动条件、未重新计算验证作用范围。

## 如何合并解读

- 空间页面条件：原生导出的 `sharedSpaces[].filter`，完整原文见下表与源文件。
- 看板全局默认：下表为页面直接可见文本。仅在出现“全局默认筛选”及“取消默认”时记录为默认；空值表示本次未观察到，不能推导为任意账号均无条件。
- 看板探索输入：`businessFilter` 与下表页面输入分别保留。`不限`、空选择与 `lackValue=true` 不能擅自翻译成某个业务范围。
- 报表内部：SQL 中显式 WHERE、动态参数宏，或原生 `openQuery` 的事件/全局/自定义筛选。应与上述两层分别核对；本轮未捕获最终提交查询，不能宣称空间条件已自动进入每一个SQL分支。
- 页面标题先于筛选加载：有报表页面等任一预期报表链接出现后再读取DOM；没有可见报表链接的页面保留加载不确定性。

## 空间页面筛选（原生原文）

### 新增分析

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

### 微小-弯月勇者

```json
{
  "junctionKind": "and",
  "taFilters": [
    {
      "calcuSymbol": "C00",
      "clusterFilter": false,
      "clusterTagFilter": false,
      "columnDesc": "",
      "columnName": "channel_id",
      "columnType": "varchar",
      "csvSize": 0,
      "filterType": "SIMPLE",
      "ftv": [
        "3057310"
      ],
      "hasDeleted": false,
      "hasHide": false,
      "hasUpperCase": false,
      "isPreset": false,
      "lackValue": false,
      "ruleType": 0,
      "selectType": "string",
      "specifiedClusterDate": "2025-12-18",
      "subTableType": "",
      "tableType": "1",
      "tagFilter": false,
      "timeRelative": "",
      "userFilter": true
    }
  ]
}
```

### app-弯月勇者

```json
{
  "junctionKind": "and",
  "taFilters": [
    {
      "calcuSymbol": "C00",
      "clusterFilter": false,
      "clusterTagFilter": false,
      "columnDesc": "channel_id",
      "columnName": "channel_id",
      "columnType": "varchar",
      "csvSize": 0,
      "filterType": "SIMPLE",
      "ftv": [
        "3057314"
      ],
      "hasDeleted": false,
      "hasHide": false,
      "hasUpperCase": false,
      "isPreset": false,
      "lackValue": false,
      "ruleType": 0,
      "selectType": "string",
      "specifiedClusterDate": "2026-10-23",
      "subTableType": "",
      "tableType": "1",
      "tagFilter": false,
      "timeRelative": "",
      "userFilter": true
    }
  ]
}
```

### 抖小-弯月勇者

```json
{
  "junctionKind": "and",
  "taFilters": [
    {
      "calcuSymbol": "C00",
      "clusterFilter": false,
      "clusterTagFilter": false,
      "columnDesc": "channel_id",
      "columnName": "channel_id",
      "columnType": "varchar",
      "csvSize": 0,
      "filterType": "SIMPLE",
      "ftv": [
        "3057315"
      ],
      "hasDeleted": false,
      "hasHide": false,
      "hasUpperCase": false,
      "isPreset": false,
      "lackValue": false,
      "ruleType": 0,
      "selectType": "string",
      "specifiedClusterDate": "2026-11-13",
      "subTableType": "",
      "tableType": "0",
      "tagFilter": false,
      "timeRelative": "",
      "userFilter": false
    }
  ]
}
```

### 外挂治理

```json
null
```

## 全部可见看板的页面筛选

| 看板 | 全局默认原文 | 探索项和当前显示值 | 加载证据 |
|---|---|---|---|
| [新增分析-首日体验](https://ta-data.feiyu.com/#/panel/panel/44_1985_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [新增分析-基础数据](https://ta-data.feiyu.com/#/panel/panel/44_1986_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [新增分析-前7日推进（角色）](https://ta-data.feiyu.com/#/panel/panel/44_1988_0) | 未观察到 | 投放媒体<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [新增分析-7日游戏进度（角色）](https://ta-data.feiyu.com/#/panel/panel/44_1989_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [畅玩月卡购买前广告分析](https://ta-data.feiyu.com/#/panel/panel/44_1792_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [首日主线节点](https://ta-data.feiyu.com/#/panel/panel/44_1786_0) | 未观察到 | 未观察到 | heading only; absence unverified |
| [前7日付费](https://ta-data.feiyu.com/#/panel/panel/44_1784_0) | 全局默认筛选<br>且<br>创角时间（时间）区间2026-06-01 00:00:00 至 2026-06-03 23:59:59 之间活跃天数（事件-创角）区间0 至 1 之间<br>清空<br>取消默认 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [首日付费分析](https://ta-data.feiyu.com/#/panel/panel/44_1783_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [叶峻嵘（进游转化观察）](https://ta-data.feiyu.com/#/panel/panel/44_1772_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [欣华需求（进游转化）](https://ta-data.feiyu.com/#/panel/panel/44_1763_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [静安需求（进游转化）](https://ta-data.feiyu.com/#/panel/panel/44_1765_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [新增分析-留存LTV（openid）](https://ta-data.feiyu.com/#/panel/panel/44_1960_0) | 未观察到 | channel_id<br>不限<br>投放媒体<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [新增分析-7日付费（角色）](https://ta-data.feiyu.com/#/panel/panel/44_1979_0) | 全局默认筛选<br>内充用户不属于分群<br>清空<br>取消默认 | 投放媒体<br>不限<br>创角时间（时间）<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [新增分析-7日增长（角色）](https://ta-data.feiyu.com/#/panel/panel/44_1991_0) | 未观察到 | 投放媒体<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [新增分析-留存LTV（角色）](https://ta-data.feiyu.com/#/panel/panel/44_1990_0) | 未观察到 | channel_id<br>不限<br>投放媒体<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [新增分析-流失定位（角色）](https://ta-data.feiyu.com/#/panel/panel/44_1987_0) | 全局默认筛选<br>内充用户不属于分群<br>清空<br>取消默认 | channel_id<br>不限<br>投放媒体<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [微小IOS流水占比监控](https://ta-data.feiyu.com/#/panel/panel/44_1844_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [全服玩家信息](https://ta-data.feiyu.com/#/panel/panel/44_1760_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [前7日游戏体验](https://ta-data.feiyu.com/#/panel/panel/44_1754_0) | 全局默认筛选<br>且<br>创角时间（时间）大于等于2026-06-01 00:00:00domain等于release内充用户不属于分群<br>清空<br>取消默认 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [英雄&阵容](https://ta-data.feiyu.com/#/panel/panel/44_1755_0) | 全局默认筛选<br>内充用户不属于分群<br>清空<br>取消默认 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [流失](https://ta-data.feiyu.com/#/panel/panel/44_1756_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [付费](https://ta-data.feiyu.com/#/panel/panel/44_1757_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [激励广告](https://ta-data.feiyu.com/#/panel/panel/44_1758_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [在线人数](https://ta-data.feiyu.com/#/panel/panel/44_1759_0) | 未观察到 | 未观察到 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【微小】大盘数据](https://ta-data.feiyu.com/#/panel/panel/44_1748_0) | 未观察到 | 空间<br>channel_id<br>3057310<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【微小】投放数据](https://ta-data.feiyu.com/#/panel/panel/44_1749_0) | 未观察到 | 空间<br>channel_id<br>3057310<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【微小】留存](https://ta-data.feiyu.com/#/panel/panel/44_1750_0) | 未观察到 | 空间<br>channel_id<br>3057310<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【微小】激活登录](https://ta-data.feiyu.com/#/panel/panel/44_1752_0) | 未观察到 | 空间<br>channel_id<br>3057310<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【微小】LTV](https://ta-data.feiyu.com/#/panel/panel/44_1751_0) | 未观察到 | 空间<br>channel_id<br>3057310<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【微小】服务器生态](https://ta-data.feiyu.com/#/panel/panel/44_1753_0) | 未观察到 | 空间<br>channel_id<br>3057310<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【app】大盘数据](https://ta-data.feiyu.com/#/panel/panel/44_2133_0) | 未观察到 | 空间<br>channel_id<br>3057314<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【app】投放数据](https://ta-data.feiyu.com/#/panel/panel/44_2134_0) | 未观察到 | 空间<br>channel_id<br>3057314<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【app】留存](https://ta-data.feiyu.com/#/panel/panel/44_2135_0) | 未观察到 | 空间<br>channel_id<br>3057314<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【app】激活登录](https://ta-data.feiyu.com/#/panel/panel/44_2136_0) | 未观察到 | 空间<br>channel_id<br>3057314<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【app】LTV](https://ta-data.feiyu.com/#/panel/panel/44_2137_0) | 未观察到 | 空间<br>channel_id<br>3057314<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【app】服务器生态](https://ta-data.feiyu.com/#/panel/panel/44_2138_0) | 未观察到 | 空间<br>channel_id<br>3057314<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【抖小】大盘数据](https://ta-data.feiyu.com/#/panel/panel/44_2211_0) | 未观察到 | 空间<br>channel_id<br>3057315<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【抖小】投放数据](https://ta-data.feiyu.com/#/panel/panel/44_2212_0) | 未观察到 | 空间<br>channel_id<br>3057315<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【抖小】留存](https://ta-data.feiyu.com/#/panel/panel/44_2213_0) | 未观察到 | 空间<br>channel_id<br>3057315<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【抖小】激活登录](https://ta-data.feiyu.com/#/panel/panel/44_2214_0) | 未观察到 | 空间<br>channel_id<br>3057315<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【抖小】LTV](https://ta-data.feiyu.com/#/panel/panel/44_2215_0) | 未观察到 | 空间<br>channel_id<br>3057315<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [【抖小】服务器生态](https://ta-data.feiyu.com/#/panel/panel/44_2216_0) | 未观察到 | 空间<br>channel_id<br>3057315<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |
| [外挂治理V1](https://ta-data.feiyu.com/#/panel/panel/44_2259_0) | 未观察到 | 账户ID<br>不限<br>查询 | an expected report link loaded; fresh DOM snapshot before filter read |

## 页面异常及覆盖边界

- 可见看板 43 张；观察到明确全局默认 5 张。
- 无报表卡片可作等待依据的页面：首日主线节点
- 错误仅为浏览时已显示的配置提示；未等待所有结果或逐报排除所有运行错误。
- 权限仅限当前账号可见范围；未审计全部成员权限、隐藏资产、已删除资产或其他账号私人资产。

[逐页证据](source/ui-board-filters.json) · [完整空间配置](source/native-export.json) · [可见个人文件夹](source/private-folders.json)
