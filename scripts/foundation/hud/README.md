# Foundation — HUD 抬头显示

## 当前职责

顶部信息栏、时间流速 UI 等抬头显示元素。属于 Foundation 的 UI 外壳部分。

## 当前实际代码所在旧路径

- `scripts/ui/controllers/main_hud_controller.gd` — HUD 控制器
- `scripts/ui/persistent/bottom_navigation.gd` — 底部导航栏（部分 HUD 职能）

## 未来迁移目标

将 HUD 相关服务迁入此目录，形成：

```text
scripts/foundation/hud/
├── hud_service.gd              # HUD 状态管理和数据提供
├── top_bar_service.gd          # 顶部信息栏服务
├── time_flow_ui_service.gd     # 时间流速 UI 服务
└── README.md
```

注意：bottom_navigation 保留在 `scripts/ui/persistent/` 中。

## 禁止新增业务逻辑

本目录只负责 HUD 显示逻辑，不负责业务数据计算。
