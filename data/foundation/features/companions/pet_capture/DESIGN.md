# 宠物捕捉 功能设计

## 1. 功能定位
属于 Companions 伙伴系统。

## 2. 功能目标
捕捉野外宠物。

## 3. 入口
- route: companions.pet_capture
- page_id: pet
- entry_sources: location.scene, intel.concept
- default_context: {"action": "pet_capture"}

## 4. 权限
所有玩家均可访问。

## 5. 数据结构
宠物数据存储在 World.state 中。

## 6. 业务规则
通过 action=pet_capture 参数切换到宠物捕捉界面。

## 7. UI 要求
宠物捕捉界面。

## 8. 验收路径
野外场景 -> 宠物捕捉

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 无 Parse Error
