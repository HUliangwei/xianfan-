# 酒馆场景

## 目标

酒馆是地点小场景中的现场互动入口。玩家从城镇卡片进入后，看到既有酒馆场景，并能通过离开入口返回原地点小场景。

## 当前实现

- 功能路由：`location.tavern`
- 页面 ID：`tavern`
- 页面外壳：`res://scripts/ui/pages/tavern_page.gd`
- 内部场景：`res://scenes/tavern/tavern_scene.tscn`

## 上下文

必需：

- `location_id`

默认：

- `from_location_scene = true`
- `return_action = "location.scene"`

## 验收

- 酒馆卡片不会落入 FeatureStub。
- 酒馆离开信号返回 `location.scene`。
- NPC 与老板互动先保留轻量入口，不阻断离开流程。
