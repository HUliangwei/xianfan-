# 图鉴 (player.codex)

## 功能概述
游戏图鉴页面，包含装备图鉴、宠物图鉴、仙术图鉴和概念百科四个分类。

## UI 结构
- TabBar：装备｜宠物｜仙术｜概念
- 搜索框
- 图鉴列表/网格

## 数据接口
- `World.get_codex_entries(category)`
- `World.is_codex_discovered(entry_id)`
- `World.state.items`

## 操作按钮
- 查看详情
- 搜索筛选
