# Save 存档系统

## 当前职责

保存、读取、自动存档、存档槽管理、数据迁移、版本兼容、旧字段修复。

## 系统归属规则

- 存档数据结构和版本兼容逻辑归此系统
- 存读档入口 UI 归 Foundation 的 `core_features/save_load/`
- 设置数据（非存档数据）归 Foundation 的 `core_features/settings/`

## 当前状态

- 目录刚创建，尚无业务脚本
- 存读档 UI 当前在 `scripts/ui/pages/save_load_page.gd`
- 功能元数据在 `data/foundation/features/system/save_load/` 下

## 未来迁移目标

```text
scripts/save/
├── save_service.gd              # 存档核心服务
├── save_migration_service.gd     # 存档数据迁移和版本兼容
├── save_slot_service.gd         # 存档槽管理
└── README.md
```

## 禁止

- 不要修改存档格式（除非有明确的版本迁移计划）
- 不要删除旧存档字段（应通过迁移服务兼容）
