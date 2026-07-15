# 村庄资源点功能设计

## 1. 功能定位

村庄资源点属于 Economy 系统，地点系统只负责提供入口和地点上下文。

## 2. 功能目标

让村庄“资源”卡片进入地点服务页的资源子面板，避免继续打开 Intel 页面。

## 3. 入口

- route: `economy.village_production`
- page_id: `location_service`
- default_context: `{"mode": "office", "sub_panel": "village_production"}`
- entry_sources: `location.scene`, `location.office`

## 4. 权限

当前不限制。

## 5. 数据结构

读取地点生产配置和资源点信息。

## 6. 业务规则

本阶段只归口入口，并提供只读资源点验收面板，不重写村庄生产结算逻辑。

## 7. UI 要求

通过 `LocationServicePage` 的 `village_production` 子面板展示资源权重、当前产出、预计产出占位和权限状态。

## 8. 验收路径

村庄地点场景点击“资源”，触发 `economy.village_production`，打开 `location_service` 并自动切到资源子面板。

## 9. 完成标准

- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册为 `location_service`
- [x] 入口经过 Foundation
- [x] 不再从资源卡片打开 Intel 页面
