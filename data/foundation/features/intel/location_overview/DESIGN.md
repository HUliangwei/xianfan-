# 地点一览功能设计

## 1. 功能定位

地点一览属于 Intel 系统，负责只读展示地点信息。

## 2. 功能目标

提供 `intel.location_overview` 路由，让地点一览不再只是页面内部动作。

## 3. 入口

- route: `intel.location_overview`
- page_id: `intel`
- entry_sources: `intel.concept`

## 4. 权限

当前不限制。

## 5. 数据结构

读取世界地点查询和地点基础数据。

## 6. 业务规则

Intel 只读展示。进入地点管理功能时必须通过 Foundation。

## 7. UI 要求

打开情报页并携带 `action=location_overview` 上下文。

## 8. 验收路径

通过 Foundation 调用 `intel.location_overview`。

## 9. 完成标准

- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] 概念百科能显示
