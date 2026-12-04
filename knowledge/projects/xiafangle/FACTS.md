# 下方了 Canonical Facts

status: current
effective_date: 2026-10-08
last_verified: 2026-10-13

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
