# Foundation — Settings 设置

## 当前职责

设置 UI 和设置存储。包括游戏设置（音量、分辨率、语言等）的显示、读取和保存。

## 当前实际代码所在旧路径

- `scripts/ui/pages/settings_page.gd` — 设置页面脚本
- `scenes/ui/pages/settings_page.tscn` — 设置页面场景
- `data/foundation/features/system/settings/` — 功能元数据

## 未来迁移目标

将设置相关服务逻辑（非 UI 部分）迁入此目录，形成：

```text
scripts/foundation/core_features/settings/
├── settings_service.gd       # 设置存储和读取服务
├── settings_page.gd          # 从 scripts/ui/pages/ 迁入
└── README.md
```

## 禁止新增业务逻辑

本目录只负责 Foundation 基础设置功能，不承载任何经济、军事、角色等业务计算。
