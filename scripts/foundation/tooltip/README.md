# Foundation — Tooltip 提示气泡

## 当前职责

游戏内提示气泡（Tooltip）系统。包括鼠标悬停提示、物品说明、技能说明等通用提示气泡。

## 当前实际代码所在旧路径

当前无独立 Tooltip 实现。提示信息可能散落在各 UI 组件中。

## 未来迁移目标

建立 Tooltip 服务：

```text
scripts/foundation/tooltip/
├── tooltip_service.gd          # Tooltip 显示管理
├── tooltip_presenter.gd       # Tooltip 内容组装
└── README.md
```

## 禁止新增业务逻辑

本目录只负责 Tooltip 的显示管理，不负责 Tooltip 内容的业务逻辑。
