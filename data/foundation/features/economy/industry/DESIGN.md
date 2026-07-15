# 产业管理 功能设计

## 1. 功能定位
属于 Economy 经济系统，入口来自底部导航。

## 2. 功能目标
查看和管理产业，包括蓝图、产线升级、管家 AI 等。

## 3. 入口
- route: economy.industry
- page_id: industry
- entry_sources: 底部导航、系统页面

## 4. 权限
所有玩家均可访问。

## 5. 数据结构
产业数据由 World 和 EconomySystem 管理。

## 6. 业务规则
产业升级需要消耗资源。

## 7. UI 要求
产业页面，含列表和详情视图。

## 8. 验收路径
底部导航 -> 产业

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 无 Parse Error
