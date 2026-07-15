# Foundation — Notice 通知

## 当前职责

游戏内通知系统。包括提示消息、通知弹出、通知队列管理等。

## 当前实际代码所在旧路径

- `scripts/ui/persistent/notification_host.gd` — 通知宿主（当前实际实现）

## 未来迁移目标

将通知服务逻辑迁入此目录，页面引用不变：

```text
scripts/foundation/notice/
├── notice_service.gd           # 通知服务和队列管理
└── README.md
```

注意：`notification_host.gd` 作为 UI 组件保留在 `scripts/ui/persistent/` 中，
其服务逻辑（通知优先级、队列、过滤等）迁入此处。

## 禁止新增业务逻辑

本目录只负责通知的显示管理，不负责通知内容的业务逻辑。
