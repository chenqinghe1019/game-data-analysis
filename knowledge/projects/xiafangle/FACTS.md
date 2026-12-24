# 下方了 Canonical Facts

status: current
effective_date: 2026-10-08
last_verified: 2026-12-24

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

## 英雄持有星级、上阵率与赛季排期对标口径（2026-12-15）
- **英雄维表与实例星级还原**：
  - 英雄配置表：`ta_ext.heroid_41`（`heroid`、`heroname`、`star` 初始星级；已确认赛季英雄 ID：萱萱 `5031`、雅典娜 `4031`；光暗传说+ 满星上限 `14` 星）。
  - 真实持有与窗口最高星级：基于 `role_obtain_log`（`init_star`）、`role_upstar_log`（`nstar`）、`role_back_star_log`（`nstar`）与 `role_lost_log` 按实例 `ins_id` 回溯；事件表 `role_id` 可能存中文名或数字 `heroid`，须同时兼容 `TRIM(CAST(role_id AS VARCHAR)) = heroname` 与 `TRY_CAST(role_id AS BIGINT) = heroid`。
  - 阵容与养成统计默认按 `#user_id` 剔除内充用户分群 `ta.user_result_cluster_41`（`cluster_name = 'cohort_20260705_114557'`）。
- **赛季切分与上阵率分母**：
  - `battle_star` 不自带 `season` 字段，按开服日（`DATE(server_open_time)`）划分赛季时，可由 `pay_log` 中 `TRY_CAST(season AS DOUBLE) IN (2.0, 3.0)` 的最早事件日定位各开服日进入 S2/S3 的切换日期，再解析 `battle_array` 取上阵英雄及星级。
  - 角色维度英雄上阵率 = 该赛季至少上阵过该英雄的去重角色数 ÷ 该赛季战斗活跃角色总数；分母包含未付费获取该英雄的玩家，低上阵率需结合同期付费率/拥有率拆清“获取意愿/门槛”与“星级养成深度”，不能直接归因为“上阵意愿不足”。
- **纯现金 vs 消费双口径边界与排期节奏**：
  - 跨项目对标《一步两步》（项目 22）计算 LTV 阶梯倍率与中大 R ARPU 时，采用两边一致的**纯现金充值口径**（`pay_log.payment > 0`，`/100` 转元，不含 `token_payment`、不剔除代金券充值）；其中下方了「遗迹探秘」对应一步两步第 7 天起的「遗迹探宝」。
  - 分析下方了内部排期活动/英雄对各生命周期节点阶梯倍率的真实贡献时，采用**消费口径**（剔除 `product_type_two = '代金券'`，现金优先否则取 `token_payment / 100`），按目标节点互斥汇总使每段全部小类贡献之和 = `100.0%`，且英雄本体后续窗口的升星/补星包（如 `萱萱升星`、`萱萱补星包`）需单拆对账。
  - 排期节奏参照：`2026-09-19` 起开服由 6 天轮 / 32~42 天进 S2（**前置前**）切为 5 天轮 / 25~31 天进 S2（**S2前置后**）；`2026-10-19` 起新 5 天排期轮次为 `抓小诡(D6-10)` → `遗迹探秘(D11-15)` → `萱萱(D15-21)+诡市寻宝(D16-20)` → `诡橱秘宝(D21-25)` → `灵异海鲜(D26-30)` 衔接 S2 雅典娜。
- **可复用 SQL**：
  - 跨项目纯现金 D1~D60 LTV 与倍率对标：[xiafangle_vs_bubu_ltv_ladder_d1_d60_cash_v41_v22.sql](../../../sql/xiafangle_vs_bubu_ltv_ladder_d1_d60_cash_v41_v22.sql)
  - 排期活动分阶段阶梯倍率贡献拆解：[xiafangle_schedule_event_stage_ltv_contrib_v41.sql](../../../sql/xiafangle_schedule_event_stage_ltv_contrib_v41.sql)
  - 英雄窗口持有最高星级 VIP 分位（P25~P95）与满星饱和度：[xiafangle_hero_window_star_percentile_by_vip_v41.sql](../../../sql/xiafangle_hero_window_star_percentile_by_vip_v41.sql)
  - 跨项目中大 R（D1>100）纯现金 D1~D30 ARPU 与付费项拆解：[bubu_vs_xiafangle_mid_high_r_d1_d30_cash_v41_v22.sql](../../../sql/bubu_vs_xiafangle_mid_high_r_d1_d30_cash_v41_v22.sql)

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

## 长端 LTV 付费小类 / 付费项按天逐日拆解监控看板（2026-12-16）
- **看板入口**：[下方了长端LTV付费小类按天拆解监控（41_2328）](https://ta-data.feiyu.com/#/panel/panel/41_2328_0)（个人空间 -> 未分组），挂载 4 张长期滚动监控报表（近 90 天已结束新增日，未满对应天数自动置 `NULL`）：
  - 报表 1（付费小类 LTV 绝对值）：[41_6571](https://ta-data.feiyu.com/#/tga/ide/41_6571) | SQL 待归档：`xiafangle_daily_pay_subcat_ltv_abs_monitor_v41.sql`
  - 报表 2（付费小类 LTV 倍率贡献）：[41_6572](https://ta-data.feiyu.com/#/tga/ide/41_6572) | SQL 待归档：`xiafangle_daily_pay_subcat_ltv_mult_monitor_v41.sql`
  - 报表 3（明确付费项 LTV 绝对值）：[41_6573](https://ta-data.feiyu.com/#/tga/ide/41_6573) | SQL 待归档：`xiafangle_daily_pay_item_ltv_abs_monitor_v41.sql`
  - 报表 4（明确付费项 LTV 倍率贡献）：[41_6574](https://ta-data.feiyu.com/#/tga/ide/41_6574) | SQL 待归档：`xiafangle_daily_pay_item_ltv_mult_monitor_v41.sql`
- **统一口径**：正式服 `domain = 'release'`、全渠道、角色维度（`#account_id`）、实际消费口径（现金优先 `payment/100`，否则 `token_payment/100`，剔除 `product_type_two = '代金券'` 及非钻石直充），关联 `ta_ext.product_id_name_41` 拆解 `product_type_one / product_type_two / product_name`，内置「大盘汇总」行。
- **时间节点结构**：进入 S2 之前（`D1 ~ D24`）逐日不间断展开（`D2增量 ~ D24增量`），进入 S2 后保留长端分段（`D25_30 / D31_45 / D46_60`）及累计关键节点（`D1/D5/D10/D15/D20/D24/D30/D45/D60`）。
- **排期对照源**：企微在线排期表 `docid = e3_ATgAOwbhADgCNlySKuNNzTkWPSVtb`（`S1: ux9c1h`、`S2: zl79oi`，优先通过本机 `wecom-cli` 读取）；10.19 改版后 S1 核心养成与循环活动节奏：`D1` 基础养成、`D3` 护符、`D5` 诡宝、`D6~D10` 抓小诡、`D8` 城墙/洗练、`D11~D15` 古墓摸金、`D15` 宝石、`D16~D20` 诡市寻宝、`D21~D25` 诡橱秘宝（`D24` 进 S2 诡灵）、`D26~D30` 海鲜/S2神像。
- **专项分析归档（一次性结论，非永久口径）**：《2026-12-16 循环馈礼与神器/诡宝 D3–D7 增量评估》原文待归档（`2026-12-16-chain-gift-and-artifact-guibao-eval.md`）。

## 推送礼包口径、同系统归组与维表陷阱（2026-12-16 线上核验）
- **配置表与推送范围**：配置表归档于 [xiafangle_popup_gifts.csv](../../../游戏项目/下方了/配置/礼包/xiafangle_popup_gifts.csv)（合并 `t_s_gift_event` 182 条与 `t_s_gumu_mysterious_gift` 9 条）。数数口径下 **`product_type_one = '事件礼包'` 基本均为推送礼包**；跨项目对标步步推送体系时默认**剔除 `英雄推送礼包`**（保留在大盘总 LTV 中）、**纳入 `古墓探秘`**（`product_type_two = '古墓探秘'` / 原始 `product_type = '古墓探秘礼包'`，对标步步 `冰川礼包 1~9`）。`升星计划 / 诡宝升星 / 萱萱升星` 归属 `活动礼包 / 升星计划`，非事件推送类。
- **同玩法系统归组原则**：`车站层数推送礼包`（通关惊喜包，≤45 元）与 `车站失败推送礼包`（车站鼓励包 1~9，6~648 元）同属车站/海岛系统；`冒险层数推送礼包` 与 `冒险失败推送礼包`（冒险鼓励包 1~9）同属主线冒险系统；跨项目配置/倍率对标时须同系统合并对齐步步 `海岛/冒险终身限购`，避免把失败鼓励包拆散后误判主玩法缺失 68~648 元档。
- **已核实的商品维表与命名陷阱**：
  - **`古墓礼包 2~8` 维表价格错位**：`ta_ext.product_id_name_41` 中 `古墓礼包 2~8` 静态 `price` 整体上移一档，单价带统计须取实付金额 `ROUND(pay_amt, 2)`（实价 `6/18/30/68/98/128/198/328/648` 元）。
  - **`乐园优惠/钜惠/放送/豪华包`（ID `1101~1108`）非大本营源晶补给**：虽在 `ta_ext.product_id_name_41` 挂在 `事件礼包 / 乐园补给`，但经 2026-04~09 正式服实购同秒 `item_log`（`change_reason = 2051`）反查，实发道具为 `马戏飞刀 + 小丑彩球`（原「恐惧乐园」活动包，原始 `product_type = 普通礼包`），并非大本营 `源晶` 或 `乐园币` 补给；推送表 `t_s_gift_event` 中产出 `源晶` 的仅 `101001~101004`（最高 30 元打包），0 条产出 `乐园币/营地币`。
  - **表内配置结构特征**：`冒险失败推送礼包`（`10001~10009`）与 `招募补给推送礼包`（`20001~20009`）9 档奖励完全一致；4 条常态 9 档线均无 `198` 元档；`招募推送`（`7001~7003`）与 `英雄推送`（`7004~7007`）存在 `param=9999999` 废弃配置。
- **跨项目推送礼包可复用 SQL**：[bubu_vs_xiafangle_d1_d30_push_pack_ex_hero_inc_tomb_v22_v41.sql](../../../sql/bubu_vs_xiafangle_d1_d30_push_pack_ex_hero_inc_tomb_v22_v41.sql)（数数已存报表 [41_6570](https://ta-data.feiyu.com/#/tga/ide/41_6570)）。

## 2026-11-30 数数空间与报表现状核查

- [完整目录与逐报配置](dashboard-audit/2026-11-30/README.md)；[逻辑及差异](dashboard-audit/2026-11-30/INTERPRETATION.md)；[空间/全局/探索筛选](dashboard-audit/2026-11-30/FILTERS.md)；[指标与依赖](dashboard-audit/2026-11-30/DEPENDENCIES.md)。
- 这是当前可见配置快照，含个人/共享历史资产；未逐报重算，已发现冲突作为待核项保留，不覆盖用户已确认业务口径。后续使用先定位空间和reportId，核对主体、金额、日期起算与分母。

## 前期体验、肉鸽配置表与官方 VIP / 核心英雄生态位口径（2026-12-17）

- **内充剔除精确写法**：`ta.user_result_cluster_41`（`cluster_name = 'cohort_20260705_114557'`）以 `#user_id` 关联 `ta.v_user_41."#user_id"` 做 `LEFT JOIN ... WHERE i.user_id IS NULL`。
- **官方 `t_s_vip` 累加经验阶梯**（1 元 = 10 VIP 经验）：`VIP0(<6元)` / `VIP1(6-30)` / `VIP2(30-90)` / `VIP3(90-200)` / `VIP4(200-500)` / `VIP5(500-1k)` / `VIP6(1k-2k)` / `VIP7(2k-4k)` / `VIP8(4k-6k)` / `VIP9(6k-9k)` / `VIP10(9k-12k)` / `VIP11(12k-18k)` / `VIP12+(>=18k)`；跨项目对标一步两步（`v_event_22` 无 `vip_level` 字段）时按截至当日动态累计纯现金充值映射到该统一阶梯。
- **肉鸽配置表 `t_s_skill_rouge` 编码与单局统计口径**：`rougue_skill.skill_chosen` 为 `array(varchar)`，须 `CROSS JOIN UNNEST(skill_chosen)` 展开；8 位技能组 ID 前 4 位 = 所属英雄 `heroid`（可关联 `ta_ext.heroid_41`），第 5 位 `1=基础 / 2=进阶 / 3=6级大招`；因 `battle_uid` 存在跨角色复用，统计单局肉鸽次数与英雄集中度须按 `(account_id, battle_uid)` 分组。
- **核心生态位英雄跨项目对照**：
  - 下方了（核心火系 + 光暗传说+）：前期主核 `判官钟馗(2010)`、首充火系 `妖狐妲己(2021)`、副C `火刃剑圣(2020)`、首只光暗 `天使神加百列(4022)`、光核 `月神嫦娥(4023)`、光辅 `光明神米莎(4021)`、暗核 `巫神瑶姬(5023)`、暗辅 `法老王荷露(5022)`。
  - 一步两步（核心水系 + 光暗传说+）：前期主核 `托尔索(5)`、首充水系 `雪女斯卡蒂(14)`、辅助 `神盾阿克(16)`、木核 `百鸟神佩吉(24)`、光核 `月神露西亚(34)`、光强卡 `万伏小蓝星(35)`、光辅 `太阳神夏夏(36)`、暗核 `时空主温温(44)`、暗功能卡 `小甜心爱洛(42)`。
- **专题分析归档（一次性结论，非永久口径）**：[2026-12-17 下方了 vs 一步两步前 14 天前期体验与 LTV 倍率深度诊断](2026-12-17-early-experience-ltv-diagnosis.md)。

## 阵容分布报表升级与升星口径补充（2026-12-21）

- **线上报表 `41_5865` 升级**：看板 [英雄&阵容（41_1589_0）](https://ta-data.feiyu.com/#/panel/panel/41_1589_0) 下的 [41_5865（【英雄&阵容】累计分层，最终阵容分布）](https://ta-data.feiyu.com/#/tga/ide/41_5865) 已升级并覆盖保存（归档 SQL：[xiafangle_5865_top20_upgraded_v41.sql](../../../output/xiafangle_5865_top20_upgraded_v41.sql)）：
  - 排名上限由 Top 5 放宽至 **Top 20**；
  - 累计付费高 R 细化为 `h_(1000,3000]`、`i_(3000,10000]`、`j_(10000,+)`（共 10 档），图内筛选器已持久化为 `b~j` 9 档（移除旧值 `h_(1000,+)`，`a_free` 保持默认不勾）；
  - 内置剔除内充用户分群 `cohort_20260705_114557`（按 `#user_id` 关联）；
  - 新增输出列 **`阵容平均星级`**（直接自 `battle_array` 提取快照星级，按 `(角色, 日期, roleid)` 去重后均值）。
- **英雄维表命名陷阱**：`ta_ext.heroid_41` 中 ID `5031` 的官方名称为 **`醒狮萱萱`**；解析 `role_upstar_log` / `battle_array` 时须同时兼容 `5031`、`'萱萱'` 与 `'醒狮萱萱'`，避免同一英雄被拆成两行。
- **看板导出边界**：数数看板右上角「更多 → 下载数据」导出的是各报表**已保存的默认参数结果**，不含页面临时未保存的 `调整参数` 覆盖；需要非默认周期/同批留存快照时，应走独立临时 SQL 查询或确认后再改默认参数。
- **逐日升星分析展示习惯**：评估前期是否存在某日集中拉升单一英雄时，除升星人数占比外优先使用 **「人均升星数」**（`英雄当日升星次数 ÷ 该层当日有升星总人数`）搭配 **「单人升星强度」**（`英雄当日升星次数 ÷ 英雄当日升星人数`），避免仅看累计全队最高星漏掉阶段性脉冲。
- **专题分析归档（一次性结论，非永久口径）**：[2026-12-21 S1→S2（D13/D21/D35）分 R 级阵容演变与加百列升星专题](2026-12-21-s1-s2-lineup-evolution-and-gabriel-upstar.md)。

## 支付宝小游戏渠道核查与埋点提示（2026-12-22）

- **事件表渠道字段陷阱**：`ta.v_event_41` 的事件渠道字段为 **`"channel_id"`**（不是 `event_channel`），筛选时统一用 `REGEXP_REPLACE(TRIM(CAST(e."channel_id" AS VARCHAR)), '\.0$', '') = '3056220'` 兼容浮点 `.0` 后缀。
- **首充解锁特殊口径**：下方了支付宝小游戏渠道做过特殊处理，**通关 1-2 即解锁首充**（跨项目对比前期转化与首充承接时以 `通关 1-2` 为锚点）。
- **已确认埋点缺口与对齐建议**：
  - 支付宝 `3056220` 下 `ta.v_event_41."#scene"` 与 `ta.v_user_41."wx_scene"` **100% 为空（未获取）**，数数侧无法按入口场景继续下钻，需去支付宝开放平台后台核对并推动前端补齐上报。
  - `active_log.node_name` 登录前节点（`BeginLoading` / `Launch` / `EndLoading`）在 `channel_id = '3056220'` 筛选下仅百余条（登录前未带渠道标识）；带渠道筛选做跨项目引导漏斗对比时，应统一从 **`Login`** 起算并按 `#distinct_id` 去重。
  - `ta_app_start` 与 `create_role` 在下方了支付宝渠道均无上报；活跃基准仍用服务端 `in_out_log`（`#distinct_id` 为 0，按 `#user_id` 去重）。
- **已保存可复用数数报表（2026-12-22，前 47 天对标一步两步）**：大盘对比 `41_6612`、Cohort 留存与 LTV `41_6613`、下方了流量来源 `41_6614`、下方了场景入口 `41_6615`、一步两步流量来源 `41_6616`、进游与 1-1~1-3 漏斗 `41_6617`、`active_log.node_name` 引导节点 `41_6618`、生命周期结构与日 ARPPU `41_6619`、累充档位结构 `41_6623`、支付宝 vs 微小分天付费小类 `41_6636`、分天明细付费项（含 `单价` 列）`41_6637`。
- **商品配置核对提示**：`ta_ext.product_id_name_41` 变更后需重跑对应报表（如 `41_6636` / `41_6637`）；2026-12-22 更新后微信小游戏侧 `未分类` 已归零（原 `冰晶` 系列归入 `冬日庆典`）。

## 单玩家付费路径与分天最终阵容看板（2026-12-24）

- **看板结构**：项目 41「游戏行为」项目空间（参考同空间看板 [资源监控（41_1968）](https://ta-data.feiyu.com/#/panel/panel/41_1968_0)）→ [单玩家付费路径与分天最终阵容（41_2349）](https://ta-data.feiyu.com/#/panel/panel/41_2349_0)，采用**上下堆叠整行全宽（大图）**布局（上方宽 `865px`、高 `504px`；下方宽 `865px`、高 `384px`）。
- **统一动态参数**：`${account_id}`（数数 SQL IDE「可变内容 / Variable」类型，默认测试值 `NYCLIOPT99DZ`；注意勿用 `${Text:...}`，因其展开为 `IN (...)` 条件表达式无法用于 `trim('...')`）+ `${PartDate:date}`（默认最近 90 天）。
- **报表 1**：[单玩家付费路径明细（41_6641）](https://ta-data.feiyu.com/#/tga/ide/41_6641)，一维表 18 列（`付费序号 / 角色ID / 角色昵称 / 区服ID / 创角日期 / 付费时间 / 付费日期 / 新增后第N天 / 赛季 / 商品ID / 付费大类 / 付费小类 / 商品名称 / 支付方式 / 现金金额_元 / 代币金额_元 / 实付金额_元 / 累计现金金额_元`）；关联 `ta_ext.product_id_name_41` 须使用 `(TRY_CAST(product_id AS BIGINT), CAST(product_name AS VARCHAR))` **双键去重关联**并直接取事件表 `e."product_name"`，严禁仅按 `product_id` 单键关联导致分类错配。归档 SQL：[xiafangle_single_player_pay_path_v41.sql](../../../sql/xiafangle_single_player_pay_path_v41.sql)。
- **报表 2**：[单玩家分天最终阵容（41_6642）](https://ta-data.feiyu.com/#/tga/ide/41_6642)，一维表 10 列（`角色ID / 创角日期 / 日期 / 新增后第N天 / 当日末次战斗时间 / 当日末次主线关卡 / 上阵英雄数 / 最终主线阵容_含星级 / 最终主线阵容 / 阵容平均星级`）；基于 `battle_star`（`battle_type = 1`）按日取末次 `battle_array` 并关联 `ta_ext.heroid_41`（兼容 `5031 -> 醒狮萱萱`、`4031 -> 雅典娜`）。归档 SQL：[xiafangle_single_player_daily_lineup_v41.sql](../../../sql/xiafangle_single_player_daily_lineup_v41.sql)。

## SLG 域外霸业与任务埋点核查（2026-12-24）

- **`slg_building_log` 与 `slg_siege_log` 中立城零重叠**：`slg_building_log` 仅记录玩家个人主城内建筑（`building_id = building_uid` 仅含 `100~2600` 共 26 个值，`action_type` 仅 `upgrade` / `build`），不含中立城修建或攻城动作。
- **`in_out_log` 未上报 `group_id` 字段**：按 `group_id` 统计 `slg_mission_finish_log` 完成率时，不能以 `in_out_log` 按 `group_id` 拆分的活跃人数作分母，需改用当日完成任务总去重人数等可用口径。
