# Companions 伙伴系统

## 当前职责

宠物、同伴、捕捉、随行逻辑。

- 宠物数据可存 World，但业务逻辑归 Companions。
- 宠物捕捉入口在 Companions（`companions.pet_capture`）

## 当前状态

- `pet_system.gd` — 宠物系统核心逻辑
- `pet_capture_system.gd` — 宠物捕捉逻辑
- 功能元数据在 `data/foundation/features/companions/pet_capture/` 下

## 系统归属规则

- 宠物业务逻辑归 Companions
- 宠物状态存储可由 World 管理
- 宠物相关的 UI 页面在 `scripts/ui/pages/pet_page.gd`

## 未来迁移目标

```text
scripts/companions/
├── pet_system.gd              # 宠物系统核心（已有）
├── pet_capture_system.gd      # 宠物捕捉逻辑（已有）
├── companion_follow_service.gd # 随行逻辑
└── README.md
```

## 禁止

- 不要在此处实现经济计算（归 Economy）
- 不要在此处实现战斗逻辑（归 Military）
