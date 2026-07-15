# 地点税收

## 功能定位

地点税收属于 Economy 系统，地点系统只负责从城主府或村长家提供入口。

## 路由

- route: `economy.location_tax`
- page_id: `location_service`
- default_context: `{"mode": "office", "sub_panel": "tax"}`

## UI 行为

进入地点服务页后自动打开税收子面板。页面展示王国标准税率、本地执行税率和管理权限。

## 权限

玩家拥有该地点或具备管理职务时可以调整税率；否则只能查看。

## 验收

- feature.json 同时保留新旧审计字段
- 缺少 `location_id` 时进入 FeatureStub
- 有权限时滑条可用
- 无权限时税率只读
