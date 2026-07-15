# 背包 (player.inventory)

## 功能概述
玩家背包管理页面，展示所有持有物品，支持装备/卸下、丢弃、使用等操作。

## UI 结构
- TabBar：装备｜消耗品｜材料｜任务物品
- 物品列表：图标 + 名称 + 数量 + 操作按钮
- 详情弹窗：属性、重量、来源说明

## 数据接口
- `World.get_inventory()`
- `World.get_equipment()`
- `World.get_item(item_id)`
- `World.equip_item(item_id, slot)`
- `World.unequip_item(slot)`
- `World.discard_item(item_id, amount)`

## 操作按钮
- 装备（仅装备类）
- 卸下（仅已装备）
- 丢弃
- 详情
