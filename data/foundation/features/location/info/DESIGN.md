# 地点信息 功能设计

## 1. 功能定位
属于 Location 地点系统，是地点服务与地点办事界面的只读信息页。

## 2. 功能目标
展示地点基本信息、产业、驻军规模、仓库规模、所属王国/家族/角色等。

## 3. 入口
- route: location.info
- page_id: location_service
- entry_sources: location.scene、location.service、location.office

## 4. 权限
默认可查看，写操作由仓库、驻军、税收等子功能自行判断。

## 5. 数据结构
读取 World.state.locations、World.state.industries、地点仓库、驻军和产出配置。

## 6. 业务规则
只读展示，缺少 location_id 时由 Foundation 进入 FeatureStub。

## 7. UI 要求
复用 LocationInfoController 和 ExpandableEntry。

## 8. 验收路径
城镇/村庄 -> 城主府/村长家 -> 概览/地点信息

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 无 Parse Error
