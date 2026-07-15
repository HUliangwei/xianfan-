# 产业蓝图 功能设计

## 1. 功能定位
属于 Economy 经济系统，是产业管理的子功能。

## 2. 功能目标
查看和管理产业蓝图。

## 3. 入口
- route: economy.industry_blueprints
- page_id: industry
- entry_sources: economy.industry
- default_context: {"action": "blueprints"}

## 4. 权限
所有玩家均可访问。

## 5. 数据结构
蓝图数据存储在 World.state 中。

## 6. 业务规则
通过 action=blueprints 参数切换到蓝图标签页。

## 7. UI 要求
产业管理页面的蓝图标签页。

## 8. 验收路径
产业管理 -> 蓝图

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 无 Parse Error
