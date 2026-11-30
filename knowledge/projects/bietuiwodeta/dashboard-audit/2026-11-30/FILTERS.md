# 别推我的塔：空间与看板筛选核查

采集日期：2026-11-30（UTC+8）。仅记录当前账号可见配置；未改动条件、未重新计算验证作用范围。

## 如何合并解读

- 空间页面条件：原生导出的 `sharedSpaces[].filter`，完整原文见下表与源文件。
- 看板全局默认：下表为页面直接可见文本。仅在出现“全局默认筛选”及“取消默认”时记录为默认；空值表示本次未观察到，不能推导为任意账号均无条件。
- 看板探索输入：`businessFilter` 与下表页面输入分别保留。`不限`、空选择与 `lackValue=true` 不能擅自翻译成某个业务范围。
- 报表内部：SQL 中显式 WHERE、动态参数宏，或原生 `openQuery` 的事件/全局/自定义筛选。应与上述两层分别核对；本轮未捕获最终提交查询，不能宣称空间条件已自动进入每一个SQL分支。
- 页面标题先于筛选加载：有报表页面等任一预期报表链接出现后再读取DOM；没有可见报表链接的页面保留加载不确定性。

## 空间页面筛选（原生原文）

### 客服空间

```json
null
```

### 数据播报

```json
{
  "junctionKind": "and",
  "taFilters": [
    {
      "calcuSymbol": "C00",
      "clusterFilter": false,
      "clusterTagFilter": false,
      "columnDesc": "环境",
      "columnName": "domain",
      "columnType": "varchar",
      "csvSize": 0,
      "filterType": "SIMPLE",
      "ftv": [
        "release"
      ],
      "hasDeleted": false,
      "hasHide": false,
      "hasUpperCase": false,
      "isPreset": false,
      "lackValue": false,
      "ruleType": 0,
      "selectType": "string",
      "specifiedClusterDate": "2026-11-16",
      "subTableType": "",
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

### 激活登录

```json
{
  "junctionKind": "and",
  "taFilters": [
    {
      "calcuSymbol": "C00",
      "clusterFilter": false,
      "clusterTagFilter": false,
      "columnDesc": "环境",
      "columnName": "domain",
      "columnType": "varchar",
      "csvSize": 0,
      "filterType": "SIMPLE",
      "ftv": [
        "release"
      ],
      "hasDeleted": false,
      "hasHide": false,
      "hasUpperCase": false,
      "isPreset": false,
      "lackValue": false,
      "ruleType": 0,
      "selectType": "string",
      "specifiedClusterDate": "2026-11-17",
      "subTableType": "",
      "tableType": "1",
      "tagFilter": false,
      "timeRelative": "",
      "userFilter": true
    }
  ]
}
```

### 别推我的塔

```json
{
  "junctionKind": "and",
  "taFilters": [
    {
      "calcuSymbol": "C00",
      "clusterFilter": false,
      "clusterTagFilter": false,
      "columnDesc": "环境",
      "columnName": "domain",
      "columnType": "varchar",
      "csvSize": 0,
      "filterType": "SIMPLE",
      "ftv": [
        "release"
      ],
      "hasDeleted": false,
      "hasHide": false,
      "hasUpperCase": false,
      "isPreset": false,
      "lackValue": false,
      "ruleType": 0,
      "selectType": "string",
      "specifiedClusterDate": "2026-11-14",
      "subTableType": "",
      "tableType": "1",
      "tagFilter": false,
      "timeRelative": "",
      "userFilter": true
    },
    {
      "calcuSymbol": "C02",
      "clusterFilter": false,
      "clusterTagFilter": false,
      "columnDesc": "服务器ID",
      "columnName": "region_id",
      "columnType": "double",
      "csvSize": 0,
      "filterType": "SIMPLE",
      "ftv": [
        199990
      ],
      "hasDeleted": false,
      "hasHide": false,
      "hasUpperCase": false,
      "isPreset": false,
      "lackValue": false,
      "ruleType": 0,
      "selectType": "number",
      "specifiedClusterDate": "2026-11-22",
      "subTableType": "",
      "tableType": "1",
      "tagFilter": false,
      "timeRelative": "",
      "userFilter": true
    }
  ]
}
```

## 全部可见看板的页面筛选

| 看板 | 全局默认原文 | 探索项和当前显示值 | 加载证据 |
|---|---|---|---|
| [【全渠道】服务器生态](https://ta-data.feiyu.com/#/panel/panel/51_2233_0) | 未观察到 | 未观察到 | expected report link loaded, fresh DOM snapshot before filter read |
| [补偿统计11.18](https://ta-data.feiyu.com/#/panel/panel/51_2241_0) | 全局默认筛选<br>事件时间小于等于2026-11-19 00:09:59<br>清空<br>取消默认 | 未观察到 | expected report link loaded, fresh DOM snapshot before filter read |
| [全服玩家信息](https://ta-data.feiyu.com/#/panel/panel/51_2223_0) | 全局默认筛选<br>且<br>环境等于release服务器ID小于199995<br>清空<br>取消默认 | 未观察到 | expected report link loaded, fresh DOM snapshot before filter read |
| [小时报](https://ta-data.feiyu.com/#/panel/panel/51_2221_0) | 全局默认筛选<br>内充玩家不属于分群<br>清空<br>取消默认 | 空间<br>环境<br>release<br>查询 | expected report link loaded, fresh DOM snapshot before filter read |
| [新增分析-7日付费（角色）](https://ta-data.feiyu.com/#/panel/panel/51_2226_0) | 未观察到 | 未观察到 | expected report link loaded, fresh DOM snapshot before filter read |
| [新增分析-7日增长（角色）](https://ta-data.feiyu.com/#/panel/panel/51_2227_0) | 未观察到 | 未观察到 | expected report link loaded, fresh DOM snapshot before filter read |
| [新增分析-留存LTV（角色）](https://ta-data.feiyu.com/#/panel/panel/51_2225_0) | 未观察到 | 未观察到 | expected report link loaded, fresh DOM snapshot before filter read |
| [激活登录](https://ta-data.feiyu.com/#/panel/panel/51_1972_0) | 未观察到 | 空间<br>环境<br>release<br>查询 | expected report link loaded, fresh DOM snapshot before filter read |
| [新增首日体验](https://ta-data.feiyu.com/#/panel/panel/51_2083_0) | 未观察到 | 空间<br>环境<br>release<br>空间<br>服务器ID<br>小于<br>查询 | expected report link loaded, fresh DOM snapshot before filter read |
| [大盘数据](https://ta-data.feiyu.com/#/panel/panel/51_2080_0) | 未观察到 | 空间<br>环境<br>release<br>空间<br>服务器ID<br>小于<br>查询 | expected report link loaded, fresh DOM snapshot before filter read |
| [投放数据](https://ta-data.feiyu.com/#/panel/panel/51_2088_0) | 全局默认筛选<br>事件时间大于等于2026-11-16 00:00:00<br>清空<br>取消默认 | 空间<br>环境<br>release<br>空间<br>服务器ID<br>小于<br>查询 | expected report link loaded, fresh DOM snapshot before filter read |
| [留存](https://ta-data.feiyu.com/#/panel/panel/51_2081_0) | 未观察到 | 空间<br>环境<br>release<br>空间<br>服务器ID<br>小于<br>查询 | expected report link loaded, fresh DOM snapshot before filter read |
| [LTV](https://ta-data.feiyu.com/#/panel/panel/51_2082_0) | 未观察到 | 空间<br>环境<br>release<br>空间<br>服务器ID<br>小于<br>查询 | expected report link loaded, fresh DOM snapshot before filter read |
| [在线时长](https://ta-data.feiyu.com/#/panel/panel/51_1984_0) | 未观察到 | 空间<br>环境<br>release<br>空间<br>服务器ID<br>小于<br>查询 | expected report link loaded, fresh DOM snapshot before filter read |
| [服务器](https://ta-data.feiyu.com/#/panel/panel/51_2234_0) | 未观察到 | 空间<br>环境<br>release<br>空间<br>服务器ID<br>小于<br>ad_platform<br>不限<br>查询 | expected report link loaded, fresh DOM snapshot before filter read |
| [付费](https://ta-data.feiyu.com/#/panel/panel/51_2235_0) | 未观察到 | 空间<br>环境<br>release<br>空间<br>服务器ID<br>小于<br>首日付费分层（创角）<br>不限<br>查询 | expected report link loaded, fresh DOM snapshot before filter read |
| [投放24h参考](https://ta-data.feiyu.com/#/panel/panel/51_2242_0) | 未观察到 | 空间<br>环境<br>release<br>空间<br>服务器ID<br>小于<br>查询 | expected report link loaded, fresh DOM snapshot before filter read |

## 页面异常及覆盖边界

- 可见看板 17 张；观察到明确全局默认 4 张。
- 所有页面均观察到预期报表链接。
- 错误仅为浏览时已显示的配置提示；未等待所有结果或逐报排除所有运行错误。
- 权限仅限当前账号可见范围；未审计全部成员权限、隐藏资产、已删除资产或其他账号私人资产。

[逐页证据](source/ui-board-filters.json) · [完整空间配置](source/native-export.json) · [可见个人文件夹](source/private-folders.json)
