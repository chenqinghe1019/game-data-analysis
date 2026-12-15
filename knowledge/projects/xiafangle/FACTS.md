# 下方了 Canonical Facts

status: current
effective_date: 2026-10-08
last_verified: 2026-12-15

## 基础
- 项目：下方了
- 用户表：ta.v_user_41
- 事件表：ta.v_event_41
- 表后缀：41
- 正式环境：domain='release'
- create_role_time：timestamp，直接使用
- 活跃事件：in_out_log
- 跨渠道唯一玩家：nb_open_id
- payment：pay_log.payment，单位分，/100 转元

## SLG 上线及商品配置复盘

- [礼包项与原生留存导出](PAYMENT_ITEMS.md)：2026-12-08核对的5107角色去重、创角0～6日、首次激活渠道标签、含代币价格分支与原生导出边界；不替换其他报表主体。

- [SLG 活跃付费与回访口径](SLG_REVIEW.md) 适用于项目 41 的 SLG 大盘、礼包和回访分析。

## 主线
- 当前（2026-12-03 后续确认）：主线原始 `map_id` 唯一。[新赛季关卡难度情况（41_6408）](https://ta-data.feiyu.com/#/tga/ide/41_6408)按原始 `map_id` 汇总，不换算轮内关卡，也不按关卡 600/601 推断轮次或作为前置通关条件。重复挑战次数与关卡编号分别核对。
- 历史（superseded，2026-12-03）：早先曾按每 600 个连续编号推导轮次和轮内编号，并考虑结合历史通关复原轮次。此方案已被上述原始 ID 口径替代；已观察到的 601 等编号仍保留为原始关卡值。
- 41_6408 人群修订（2026-12-04，「排查SQL结果」）：按对应赛季进入前 7 个自然日内至少活跃 5 个不同日期筛选，进入当天不计。此前固定 `map_id > 18` 的门槛已被替代，关卡展示起点改由上述活跃人群的赛前最大关卡分布确定。助手将用户所述「40%中位数」解释为第 40 百分位（P40），仍待核对最终 SQL 的分位算法、计算分组及边界。
- 2026-12-03 用户在「SQL编写」确认 `battle_type` 枚举：1 主线、2 日常副本、3 海盗探险、4 公会 Boss、5 竞技场、6 古墓探秘、7 诡矿、8 合作试炼。该枚举适用于项目 41。
- 开始事件：battle_star
- 结算事件：battle_result
- 正常通关：result=1 且 duration<>0；duration IS NULL 也按正常通关
- 跳关：result=2，或 result=1 且 duration=0
- `battle_result` 字段类型陷阱（2026-12-09 核实）：`ta.v_event_41` 中 `battle_result` 实际存储为数值型双精度（导出为 `'1.0'` 胜利、`'0.0'` 失败），SQL 判胜负时优先使用 `TRY_CAST(battle_result AS double) = 1.0` / `= 0.0`，避免直接用字符串 `IN ('1', '0')` 漏匹配。
- 合作试炼：battle_type=8
- 海岛/海盗探险：battle_type=3

## 首日付费分层
- a_free = 0
- b = (0,6]
- c = (6,30]
- d = (30,100]
- e = (100,300]
- f = (300,500]
- g = (500,1000]
- h = >1000

## 微信小游戏首日付费路径及占比（角色维度）

- 适用范围：项目 41 微信小游戏新增角色的首日付费路径报表。渠道筛选沿用 `ta_ext.channel_id_41` 中的「微信小游戏」。数据来自 `ta.v_user_41` 与 `ta.v_event_41`。
- 以 `#account_id` 为角色键，按角色确定首次创角、创角当日的付费事件、首日金额、路径和付费分层。同一 `nb_open_id` 下的不同角色分别计数，角色之间的订单和路径分别计算。此规则限本报表，跨渠道唯一玩家分析仍按其现有口径。
- 路径明细的付费人数占比以该路径的首日付费角色数为分子、同汇总范围内的首日付费角色数为分母。付费金额占比用对应的首日金额分别作分子、分母。「总汇总」和各付费档分别计算分母。未付费角色排除在两个分母之外，R0 两项占比都显示 0%。
- 来源：2026-11-24 ChatGPT「SQL占比计算」，用户后续明确要求改为角色维度。该报表早期的 `nb_open_id` 跨角色合并方案标为历史版本（superseded，2026-11-24）。本条记录已确认的报表口径，完整角色版 SQL 尚无可核实的执行结果。

## 微小、抖小留存看板维护与导出

- 2026-12-07 用户在 ChatGPT「下载看板数据」确认：在原报表补齐第 2–45 日逐日留存，并保留已有的远期列。按[微小留存](https://ta-data.feiyu.com/#/panel/panel/41_1466_0)和[抖小留存](https://ta-data.feiyu.com/#/panel/panel/41_2066_0)各自的看板筛选导出[注册留存](dashboard-audit/2026-11-30/reports/3914.md)与[存量付费用户留存 new](dashboard-audit/2026-11-30/reports/3915.md)，保留 `nb_open_id` 主体及原报表指标定义。两个看板共用原报表，变更前核对其他引用看板。临时逐日副本方案已被原报表补列替代（superseded，2026-12-07）。
- 验收：分别确认两渠道筛选，直接在各自看板导出四份结果，验收表头的第 2–45 日连续性，将对应表回填至指定企微工作表时保留 A、B 列公式。已核对交付工作簿《微小抖小_付费与注册留存_20261207》的四张表及远期列；企微写入未验收。
- 待核验：2026-11-30 归档的[付费留存 SQL](dashboard-audit/2026-11-30/sql/3915.sql)在第 210–360 日列复用第 180 日的分子和分母计算，工作簿中微小付费已成熟的第 210 日样本也全部与第 180 日值相同。远期列保留用于兼容，独立远期留存须先复核当前线上 SQL 的计算再引用。逐日版实际 SQL 尚未取得。

## 渠道
渠道配置表：ta_ext.channel_id_41。

字段定义：
- channel_id：varchar，渠道ID。
- channel_type：varchar，渠道类型。
- channel_name：varchar，渠道名称。
- gravity_app_id：double，Gravity APPID / 应用ID映射字段。

渠道名称、渠道类型等展示字段应优先关联 ta_ext.channel_id_41 获取，不要仅依赖硬编码。
- active_channel / event_channel 等渠道ID字段：统一 cast 为 varchar 后与 channel_id 关联。
- ge_app_id / APPID 映射：标准化数值类型后与 gravity_app_id 关联；建议 try_cast(trim(cast(app_id as varchar)) as double)。
- gravity_app_id 可能一对多对应多个 channel_id；用于流水、ROI等汇总前必须先确认映射粒度，避免 JOIN 放大。

当前后台渠道：
- 3056210 TapTap
- 3056211 微信小游戏
- 3056214 抖音小游戏
- 3056215 官方Apple渠道
- 3056218 主播直播体验包
- 3056219 抖音直播投放包
- 3056220 支付宝小游戏
- 3056221 好游快爆
- 3056222 官方Android渠道

指定微信转端报表端包池：3056210 / 3056215 / 3056219。
active_channel=3056211 且后续进入端包池 → 转端用户。
active_channel 本身在端包池且行为渠道在端包池 → 端包用户。
流水类转端用户按 0.4 折算；汇总=端包原值+转端×0.4；人数不折算。

## 流失/大R
- 流失：距今 >=3 天未登录。
- 介入门槛：总付费 >=5000。
- 大R专题：累充 >=100000。

## 新增 30 日内流失及 30~59 日 / 60 日以上回流口径（2026-12-15）
- **适用范围**：项目 41 微信小游戏（关联去重后的 `ta_ext.channel_id_41`，`channel_name = '微信小游戏'` / `3056211`）买量归因人群（`ad_platform` 非空且非空字符串，排除 `natural` / `自然量`；`active_channel` 与 `ad_platform` 均取同一 `nb_open_id` 最早创角角色的用户表属性），按 `nb_open_id` 全局首次登录自然周（周一至周日）统计。
- **线上核验结论（2026-12-15）**：`ta.v_event_41` 的 `in_out_log` 不存在 `domain IS NULL` 漏数，与不限事件 `domain` 及三事件并集（`ta_mg_show` / `active_log` / `in_out_log`）结果基本一致，可直接用 `in_out_log`（`domain = 'release'`）判活跃与首登。
- **目标群体与互斥加总**：固定以新增后 30 日内（`D1~D30`，即 `login_date <= first_login_date + 29`）流失掉的玩家为总群体，剔除 8~29 天短期断登被误算为回流，严格满足 `新增30日内流失人数 = 流失后再没登录人数 + 30至59日回流人数 + 60日以上回流人数`：
  - `30至59日回流`：D1~D30 内末次登录后，间隔 `30~59` 天再次登录；
  - `60日以上回流`：D1~D30 内末次登录后，间隔 `>= 60` 天再次登录；
  - `流失后再没登录`：未发生上述 D1~D30 内 `>= 30` 天断登回流，且全局最后一次登录落在 D1~D30 内并连续满 7 天（`last_login_date + 7 <= 昨日`）再未登录。
- **整周成熟门槛**：以周日 `week_end = week_start + 6` 的 D30（`week_start + 35`）为基准：`week_start + 42 <= 昨日` 才输出新增 30 日内流失人数与占比；`week_start + 94 <= 昨日` 才输出 `30至59日回流占比`；`week_start + 95 <= 昨日` 才输出 `60日以上回流占比` 与 `30日及以上回流总占比`；未成熟周输出 `NULL`。
- **可复用 SQL**：主脚本 [xiafangle_wx_ad_nb_openid_d30_churn_30_60_return_weekly_v41.sql](../../../sql/xiafangle_wx_ad_nb_openid_d30_churn_30_60_return_weekly_v41.sql)；多口径单扫核查模板 [check_xiafangle_7d_churn_anomaly_v41.sql](../../../sql/check_xiafangle_7d_churn_anomaly_v41.sql)。

## 前期流失行为排查与滚服对比口径（2026-12-04 / 2026-12-08）
- **支付宝小游戏关联**：`channel_id = '3056220'`；渠道关联前先标准化去小数（避免 `3056220` vs `3056220.0` 匹配失败），用户维度按 `#account_id` 关联。
- **流失行为事件过滤与明细提取**：
  - 剔除噪声事件：`ta_mg_hide`、`ta_mg_show`、`item_change_day`、`battle_check`。
  - 明细提取：`recruit_log` 统计 `gacha_type` 与 `gacha_num`；`role_upadv_log`、`role_lost_log`、`role_reborn_lv_log`、`role_obtain_log` 均可取 `role_id`；`money_log`、`item_log` 提取 `item_name + num`；`task` 与 `guide` 可关联配置表转可读名称。
- **主线任务领奖与关卡对照**：
  - 主线任务领奖筛选 `task_type = 4`（例如前期转化漏斗中的主线任务 ID `40003`、`40004`、`40005`）。
  - 与弯月关卡编号对照：下方了 `3` 关对应 `1-3`、`4` 对应 `2-1`、`6` 对应 `2-3`、`7` 对应 `3-1`。
- **流失定义与拆解规范**：关卡停留流失区分通关/未通关，核心关注通关后未进入下一关（无下一关开始事件）的玩家；按各关卡各自流程拆解，不笼统按总流失人数占比汇报，输出明细优先替换为中文名称。
- **滚服率对比（下方了 vs 一步两步，2026-12-08）**：需拆分区服 ID，且两款游戏的开服日期须支持**单独筛选**。

## 合服
- zone_id 在玩家事件中首次出现日期定义合服起始日。
- 区服范围按 zone_id 升序切分。
- 最后一个 zone 上限取合服后7日活跃玩家最大 region_id。
- 合服后7日包含合服当天。
- 合服前/后 LTV 贡献使用对应新增人数作为分母。
- 需要包含未成熟样本的合服专题，以专题明确规则为准。

## 矿脉
- mining_log 任意记录：矿脉参与。
- change_reason=1：占领参与。
- change_reason=3：掠夺参与。
- season 取周期内最后一次 in_out_log 非空公共属性；1=S1，2=S2。
- 人均占领次数=占领总次数/占领参与人数。
- 人均抢夺次数=抢夺总次数/抢夺参与人数。

## 关联
- 当前分群：ta.user_result_cluster_41，#account_id 转 varchar 关联 #varchar_id。
- 历史标签：ta.history_tag_41，用户标签 #user_id -> #long_id。

## 2026-11-30 数数空间与报表现状核查

- [完整目录与逐报配置](dashboard-audit/2026-11-30/README.md)；[逻辑及差异](dashboard-audit/2026-11-30/INTERPRETATION.md)；[空间/全局/探索筛选](dashboard-audit/2026-11-30/FILTERS.md)；[指标与依赖](dashboard-audit/2026-11-30/DEPENDENCIES.md)。
- 这是当前可见配置快照，含个人/共享历史资产；未逐报重算，已发现冲突作为待核项保留，不覆盖用户已确认业务口径。后续使用先定位空间和reportId，核对主体、金额、日期起算与分母。
