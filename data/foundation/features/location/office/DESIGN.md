# 城主府/村长家 功能设计

## 1. 功能定位
属于 Location 地点系统，是城镇/村庄管理的正式办事入口。

## 2. 功能目标
让玩家从城主府或村长家进入城管/村管服务，而不是把专属 NPC 放入角色页。

## 3. 入口
- route: location.office
- page_id: location_service
- entry_sources: location.town_office_card、location.village_head_house_card

## 4. 权限
默认可查看。写操作依赖 LocationPermissionService.can_player_manage。

## 5. 数据结构
读取地点基础数据、市场汇总、仓库、驻军、税收、玩家家族 ID。

## 6. 业务规则
无管理权限时只读；仓库、驻军、税收复用现有 Controller。

## 7. UI 要求
左侧显示城管/村管模型占位和对话框，右侧显示地点管理页签。

## 8. 验收路径
城镇 -> 城主府卡片 -> 城管办事；村庄 -> 村长家卡片 -> 村管办事。

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 概念百科能显示
