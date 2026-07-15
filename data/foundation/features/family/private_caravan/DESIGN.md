# 家族私商功能设计

## 1. 功能定位

家族私商入口属于 Family 系统，商队计算和行程仍由 Economy 系统负责。

## 2. 功能目标

提供明确的家族私商 feature_id 和 Foundation 路由。

## 3. 入口

- route: `family.private_caravan`
- page_id: `caravan`
- entry_sources: `family.info`

## 4. 权限

当前要求提供 `family_id`。后续可加家族管理权限。

## 5. 数据结构

复用商队数据，并用 `caravan_scope=family` 区分入口来源。

## 6. 业务规则

本阶段不重写私商经济规则。

## 7. UI 要求

打开商队页面并携带家族上下文。

## 8. 验收路径

通过 Foundation 调用 `family.private_caravan` 并传入 `family_id`。

## 9. 完成标准

- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] 缺少 context 时有 FeatureStub
