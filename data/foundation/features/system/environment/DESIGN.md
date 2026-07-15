# 游戏环境参数功能设计

## 1. 功能定位

游戏环境参数属于 Foundation 基础系统，负责统一读取默认游戏参数、展示参数说明，并保存玩家或开发者的运行时覆盖值。

## 2. 功能目标

玩家可以查看世界、经济、军事、角色、事件和修仙参数。可编辑参数可以在页面中修改、单项重置或全部重置。

## 3. 入口

- route: `system.environment`
- page_id: `game_environment_page`
- entry_sources: `system.settings`, `system.menu`

## 4. 权限

默认对玩家可见。只读参数展示但不可修改。

## 5. 数据结构

- `default_game_params.json`: 参数默认值。
- `game_param_schema.json`: 参数名称、类型、范围、是否可编辑、说明。
- `user://game_environment_overrides.json`: 用户覆盖值。

## 6. 业务规则

读取优先级为运行时覆盖值、用户覆盖值、默认值。页面不能直接修改默认参数文件。

## 7. UI 要求

页面按系统分组展示参数名、参数 key、当前值、默认值、是否已修改、是否可编辑和说明。可编辑参数提供输入、应用和重置按钮。

## 8. 验收路径

打开系统菜单，点击“游戏环境参数”。

## 9. 完成标准

- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 概念百科能显示
- [x] 参数数据文件存在
