# 队伍 (player.team)

## 功能概述
玩家队伍管理页面，展示同行 NPC 列表，支持查看详情、离队、调整等操作。

## UI 结构
- 队伍列表：名称｜职业｜关系｜状态
- ExpandableEntry 展开详情：属性、装备、好感度

## 数据接口
- `World.get_team_members()`
- `World.get_npc(npc_id)`

## 操作按钮
- 查看详情 → character 页面
- 离队
- 调整顺序
