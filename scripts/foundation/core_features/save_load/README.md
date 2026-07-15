# Foundation — Save/Load 存读档入口

## 当前职责

存读档入口和基础 UI。作为 Foundation 层的存读档入口点，负责 UI 交互部分。
底层存档结构、数据迁移等业务逻辑归 `scripts/save/` 系统。

## 当前实际代码所在旧路径

- `scripts/ui/pages/save_load_page.gd` — 存读档页面脚本
- `scenes/ui/pages/save_load_page.tscn` — 存读档页面场景
- `data/foundation/features/system/save_load/` — 功能元数据

## 未来迁移目标

将存读档入口服务迁入此目录，形成：

```text
scripts/foundation/core_features/save_load/
├── save_load_entry_service.gd  # 存读档入口服务（UI 交互层）
└── README.md
```

注意：存档数据结构、版本兼容、自动存档等核心逻辑归 `scripts/save/`，不放在此处。

## 禁止新增业务逻辑

本目录只负责存读档的 UI 入口，不负责存档数据结构设计和版本迁移逻辑。
