# 地点下辖村庄 功能设计

## 1. 功能定位
属于 Location 地点系统，是地点服务的子功能。

## 2. 功能目标
查看地点下辖的村庄列表和村庄信息。

## 3. 入口
- route: location.villages
- page_id: location_service
- entry_sources: location.service, location.info
- default_context: {"sub_panel": "villages"}

## 4. 权限
需要指定有效的 location_id。

## 5. 数据结构
村庄数据存储在 World.state.locations 中。

## 6. 业务规则
通过 sub_panel=villages 参数切换到村庄标签页。

## 7. UI 要求
地点服务页面的村庄标签页。

## 8. 验收路径
地点服务 -> 下辖村庄

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 缺少 location_id 时进入 FeatureStub
- [x] 无 Parse Error
