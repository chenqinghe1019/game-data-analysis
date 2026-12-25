# 字段、事件与类型易错清单

status: current
effective_date: 2026-10-08
last_verified: 2026-12-16

## 高频易错
- 下方了主线开始：battle_star，不是 battle_start。
- 暴弹飞射战斗开始：battle_start。
- 下方了 v41，弯月勇者 v44，步步 v22，暴弹飞射 v42，萝卜4 v37。
- 下方了 payment /100；暴弹 payment 不 /100。
- create_role_time 在不同项目历史数据中类型不完全一致，写 SQL 前确认 timestamp / Unix 秒。
- history_tag.$tag_date 为 integer YYYYMMDD，不是 date。
- 历史用户标签用 #user_id -> #long_id；当前字符串分群通常用 #account_id -> #varchar_id。
- ad_platform 默认只从用户表取。
- 文本缺失统一“未获取”，不要混用“未知”“未填写”。
- COALESCE 不能混 varchar 与 integer。
- role_id 不等于英雄名/英雄ID。
- 下方了英雄事件（`role_obtain_log` / `role_upstar_log` / `role_back_star_log` / `role_lost_log`）中的 `role_id` 既可能存英雄中文名也可能存数字 `heroid`，关联 `ta_ext.heroid_41` 时需同时兼容名称与数字 ID。
- 下方了 `battle_star` 不自带 `season` 字段，按赛季拆解上阵时不可直接取 `battle_star.season`，需由 `pay_log.season` 按开服日定位 S2/S3 切换日期后再按事件日切分。
- battle_uid 需要与账号联合去重时，使用 #account_id + battle_uid。
- 在线时长需按项目指定事件；不能跨项目默认使用同一字段。
- invite_log.success 的业务含义按项目已确认规则使用，不按字段名直觉解释。
- 生命周期 cohort 日期参数不能截断后续事件窗口。
- 一步两步（v22）推送礼包原始 `product_type` 为 `PayStorePopUp`（非中文 `'推送'`）；买金券为 `product_type = 'PayStoreVoucher'`，金券消耗为 `pay_log.change_reason = 5` 且 `payment = 0`，统计商品级实际消费须剔除买金券并按 `product_id` 历史现金中位单价还原 `change_reason = 5` 金额。
- 下方了（v41）`ta_ext.product_id_name_41` 中 `古墓礼包 2~8` 静态 `price` 存在错位，单价带统计须优先用订单实付 `ROUND(pay_amt, 2)`。
- 不可仅凭商品维表中文名或二级分类断定礼包道具内容（如下方了 `1101~1108` `乐园优惠/钜惠/放送/豪华包` 虽归入 `事件礼包/乐园补给`，同秒 `item_log` 实发为「恐惧乐园」飞刀/彩球，并非源晶）；缺原配置表时应以 `pay_log` 关联同秒 `item_log`/`money_log` 验证实发内容。
- **数数 SQL 图表百分比展示与图内筛选器规范（2026-12-22 核实，替代此前 `×100` 临时做法）**：数数科技 SQL IDE 的「添加图表」面板内置 **8 种图表**（含 `一维表`、`交叉表`、`折线图`、`柱状图` 等）及两项核心能力：① 每个指标胶囊下拉菜单支持 **`数字展示格式 → 2 位百分数`**（或 `自定义设置 → 百分比`），可直接把 SQL 输出的 `0~1` 四位小数转为精确 `xx.xx%`；② 右侧底部 **`图内筛选器`** 可拖入任意维度/指标，直接在看板卡片上生成可搜索/多选的动态筛选器。因此 **SQL 中所有渗透率/参与率/留存率/占比统一输出 `0~1` 四位小数（推荐 `ROUND(num * 1e0 / NULLIF(den, 0), 4)`，避免 Trino 中 `BIGINT * 1.0 / BIGINT` 被隐式截断为低精度 `DECIMAL`）**，通过「添加图表」转化为百分比展示并挂接 `图内筛选器`；严禁把多条低数值或量级悬殊的指标硬画在同一单轴折线图上。
- 下方了（v41）神器升星事件 `role_art_upstar_log.nstar` 存在埋点 Bug，实记为神器等级（1~7056）而非星级；实际升星后星级须取 `CAST(try_cast(ostar AS double) AS int) + 1`（`ostar = -1 → 0星`，`4 → 5星`，`9 → 10星`，`14 → 15星`，`19 → 20星`，`29 → 30星`）。且 `role_art_back_star_log` 会将该神器实例 `ins_id` 重置为 `-1`（未激活），还原任意节点真实当前星级时须合并 `role_art_upstar_log`（`ostar + 1`）与 `role_art_back_star_log`（`-1`），按 `(#user_id, ins_id)` 取 `max_by(state_star, "#event_time")`。**另注：12.21 调整仅将升 10★/20★ 所需星辰石数值下调为原 5★/15★ 数值，实际开技能与达标/分层标准仍为 `≥10★ / ≥20★ / ≥30★`，不得用 `≥5★` 作为达标门槛；且统计 `item_log` 中星辰石（`item_id IN (1000105, 1000106)`）消耗时，必须以 `change_reason = 791`（神器升星消耗）扣减 `change_reason = 793`（重置星级返还）计算净消耗，避免玩家反复回退重洗导致重复计数。**
- 下方了（v41）`ta_ext.change_reason_41` 存在字段拼写错误：原因 ID 列名为 **`change_reson`**（少字母 `a`，不是 `change_reason`），中文说明列为 `reason_name`。
- 下方了（v41）`item_log` 中高级招募道具为 **`item_id = 1000006`（`高级灵签`，`change_type = 1` 表示获取）**；2026-12-21 版本 4 项高抽投放调整对应 `change_reason`：`14345`（`领取在线奖励`，最后一档 5→10）、`4098`（`任务宝箱奖励领取`，七日目标成就第一档 5→10）、`4097`（`任务奖励领取`，七日目标第二天合并后 6 个任务各加 2 总计 12）、`14401`（`领取新人特惠`，6 元首充首日和次日各增 5 抽）。
- 下方了（v41）`product_type_two = '循环馈礼'`（`连锁礼包`）下存在两套同名不同 `product_id` 的 SKU，须以 `product_id` + `item_log` 核验区分（2026-12-25 实查）：**`200103 / 200106 / 200109 / 200112 / 200115`**（开服 `D4~D6`，12/30/68/98/128 元，`change_reason = 2059`）全部实发星辰石 **`1000105`**（6~40 颗），应计入 **`神器相关 / 神器全线`**；而 **`14001003 / 14001006 / 14001009 / 14001012`**（开服 `D15+`）与 `2001xx` 同名（如均叫 `连锁特惠礼包6`），但实发 `2200053 / 2300021`、**不含星辰石**，严禁按 `product_type_two` 或 `product_name` 整类归入神器。

## 需要先核查再写
- 支付单位
- 时间字段类型
- 商品维表匹配键
- JSON/varchar 数组字段结构
- 事件公共属性 season/channel_id 是否确实存在于当前表
