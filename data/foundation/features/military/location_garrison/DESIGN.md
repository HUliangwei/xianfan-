# 地点驻军管理

## 功能定位

地点驻军属于 Military 系统。地点服务页只提供入口，实际调配界面由 `MilitaryTransferPage` 承担。

## 路由

- route: `military.location_garrison`
- page_id: `military_transfer`
- default_context: `{"left_type": "location_garrison", "right_type": "player_team", "allowed_panels": ["location_garrison", "player_team", "disband"]}`

## UI 行为

从城主府或村长家的驻军入口打开，左侧默认显示地点驻军，右侧默认显示玩家队伍。

## 权限

具备地点管理权限时可以调配士兵；权限不足时应只能查看或由调配页面禁用写操作。

## 验收

- feature.json 同时保留新旧审计字段
- 缺少 `location_id` 时进入 FeatureStub
- page_id 已在 UiPageRegistry 注册
- 入口经过 Foundation
