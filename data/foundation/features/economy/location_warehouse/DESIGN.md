# 地点仓库 功能设计

## 1. 功能定位
属于 Economy 经济系统，是地点服务的子功能。

## 2. 功能目标
管理城镇/村庄公共仓库，支持物品转入转出。

## 3. 入口
- route: economy.location_warehouse
- page_id: location_service
- entry_sources: location.service
- default_context: {"sub_panel": "warehouse"}

## 4. 权限
需要指定有效的 location_id。

## 5. 数据结构
仓库数据存储在 World.state.locations 中。

## 6. 业务规则
通过 sub_panel=warehouse 参数切换到仓库标签页。

## 7. UI 要求
地点服务页面的仓库标签页。

## 8. 验收路径
地点服务 -> 仓库

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 缺少 location_id 时进入 FeatureStub
- [x] 无 Parse Error
