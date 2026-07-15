# Foundation — Popup 弹窗

## 当前职责

游戏内弹窗系统。包括通用弹窗宿主、弹窗管理、弹窗队列等。

## 当前实际代码所在旧路径

- `scripts/ui/popups/popup_host.gd` — 弹窗宿主
- `scripts/ui/popups/base_popup.gd` — 基础弹窗组件

## 未来迁移目标

将弹窗服务逻辑迁入此目录：

```text
scripts/foundation/popup/
├── popup_service.gd            # 弹窗队列和生命周期管理
└── README.md
```

注意：`popup_host.gd` 和 `base_popup.gd` 作为 UI 组件保留在 `scripts/ui/popups/` 中，
弹窗服务层逻辑迁入此处。

## 禁止新增业务逻辑

本目录只负责弹窗的显示管理，不负责弹窗内容的业务逻辑。
