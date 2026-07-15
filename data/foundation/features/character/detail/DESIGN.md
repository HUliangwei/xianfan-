# 角色详情 功能设计

## 1. 功能定位
属于 Character 角色系统，入口来自 NPC 卡片和情报页。

## 2. 功能目标
查看玩家或 NPC 的详细角色信息。

## 3. 入口
- route: character.detail
- page_id: character
- entry_sources: NPC 卡片、情报页

## 4. 权限
所有角色均可查看。

## 5. 数据结构
角色数据存储在 World.state 中。

## 6. 业务规则
玩家和标准 NPC 使用统一角色详情组件。

## 7. UI 要求
角色详情页面，含属性、装备、关系标签页。

## 8. 验收路径
NPC 卡片 -> 查看角色 -> CharacterPage

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 无 Parse Error
