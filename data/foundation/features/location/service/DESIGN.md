# 地点服务面板 功能设计

## 1. 功能定位
属于 Location 地点系统，入口来自地点一览、城镇城主府卡片和村庄村长家卡片。

## 2. 功能目标
综合管理地点的税收、仓库、村庄等功能。

## 3. 入口
- route: location.service
- page_id: location_service
- entry_sources: intel.location_overview、location.town_office_card、location.village_head_house_card

## 4. 权限
需要指定有效的 location_id。

## 5. 数据结构
地点数据存储在 World.state 中。

## 6. 业务规则
通过 sub_panel 参数切换不同子功能。mode=office 时显示城管/村管左侧办事区和右侧管理页签。

## 7. UI 要求
地点服务页面，含信息、税收、仓库、村庄等标签页。office 模式左侧显示城管/村管模型占位和对话框，右侧显示概览、市场盈亏、户口分配、仓库、驻军、税收、商队。

## 8. 验收路径
情报页 -> 地点一览 -> 地点详情 -> 地点管理
城镇 -> 城主府卡片 -> 城管办事
村庄 -> 村长家卡片 -> 村管办事

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 无 Parse Error
