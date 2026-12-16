# 步步（一步两步）礼包配置归档

更新日期：2026-12-16

## 文件说明
- `bubu_all_gifts.csv`：全量充值商店表解析结果（1,547 条），含 `礼包ID`、`礼包分类`、`关联活动ID`、`关联活动名称`、`礼包名称`、`礼包价格(元)`、`购买获得(解析)`、`原始PayAward`、`StoreType`、`Lab`、`抖音差异`。
- `bubu_popup_gifts.csv`：推送礼包（`StoreType = PopUp`，216 条）专项解析明细。

## 口径说明
- 价格单位已由原表「分」换算为「元」。
- `PayAward` 按 `item_id;数量|...` 解析，同 `item_id` 已自动合并数量，并对照步步道具表还原物品名称。
- 活动礼包通过 `Param1` 关联活动表的 `ActivityID`（已排除 `MonthCard`、`BattlePass`、`FristSpec`、`PaySign`、`LinkPay` 等非活动类型）。
- 未在现有分类清单中的礼包，`礼包分类` 列保持留空，待后续补充。
