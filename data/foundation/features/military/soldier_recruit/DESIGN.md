# 士兵招募功能设计

## 1. 功能定位

士兵招募属于 Military 系统，情报系统可以提供入口，但实际业务归军事系统。

## 2. 功能目标

统一登记 `military.soldier_recruit`，避免招募入口只存在于情报页。

## 3. 入口

- route: `military.soldier_recruit`
- page_id: `military_transfer`
- entry_sources: `intel.soldier_recruit`

## 4. 权限

当前不限制。后续可接入兵役、地点或阵营权限。

## 5. 数据结构

复用士兵花名册和军事调动数据。

## 6. 业务规则

本阶段只完成路由归口，不重写招募玩法。

## 7. UI 要求

进入军事调动页面并携带 `action=solider_recruit` 上下文。

## 8. 验收路径

通过 Foundation 调用 `military.soldier_recruit`。

## 9. 完成标准

- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] 概念百科能显示
