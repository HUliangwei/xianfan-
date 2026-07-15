# Foundation — Accessibility 可访问性

## 当前职责

UI 缩放、字体、可访问性选项。为有不同需求的玩家提供界面调整功能。

## 当前实际代码所在旧路径

当前无可访问性相关独立代码。相关设置可能散落在 settings_page 中。

## 未来迁移目标

建立可访问性服务：

```text
scripts/foundation/core_features/accessibility/
├── accessibility_service.gd    # 可访问性设置管理
└── README.md
```

## 禁止新增业务逻辑

本目录只负责 UI 可访问性设置，不承载任何业务逻辑。
