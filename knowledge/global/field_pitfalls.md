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

## 需要先核查再写
- 支付单位
- 时间字段类型
- 商品维表匹配键
- JSON/varchar 数组字段结构
- 事件公共属性 season/channel_id 是否确实存在于当前表
