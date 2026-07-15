# Foundation — System Menu 系统菜单

## 当前职责

系统菜单、暂停、退出、返回。包括 ESC 键处理、暂停菜单、退出确认等基础 UI 交互。

## 当前实际代码所在旧路径

- `scripts/ui/shell/game_shell.gd` — 系统菜单逻辑当前由 game_shell 处理
- ESC / 返回逻辑散落在 game_shell 和各页面中

## 未来迁移目标

将系统菜单相关服务迁入此目录，形成：

```text
scripts/foundation/core_features/system_menu/
├── system_menu_service.gd      # 系统菜单状态管理
├── esc_handler_service.gd      # ESC 键统一处理
└── README.md
```

## 禁止新增业务逻辑

本目录只负责系统菜单和导航交互，不承载任何业务逻辑。
