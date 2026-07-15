# Cultivation 修仙系统

## 当前职责

修仙系统，包括灵根、功法、仙门、秘境、丹药、炼器、灵石、宗门任务等。

## 当前状态

- 设计未稳定，修仙相关代码当前在 `scripts/incubator/cultivation/` 中
- 功能元数据在 `data/foundation/features/incubator/cultivation_entry/`、`data/foundation/features/incubator/sect/`、`data/foundation/features/incubator/secret_realm/` 下
- 路由在 `scripts/foundation/routes/incubator_routes.gd` 中

## 迁移规则

- 设计稳定后，从 `scripts/incubator/cultivation/` 迁入此目录
- 迁移时需要同步更新 feature.json 的 system_id 从 `incubator` 改为 `cultivation`
- 需要新建 `scripts/foundation/routes/cultivation_routes.gd`
- 需要在 `data/foundation/features/` 下创建 `cultivation/` 子目录

## 未来迁移目标

```text
scripts/cultivation/
├── cultivation_service.gd       # 修仙核心服务
├── sect_service.gd              # 仙门服务
├── secret_realm_service.gd      # 秘境服务
└── README.md
```

## 禁止

- 在设计未稳定前，不要在此目录添加业务脚本
- 修仙相关功能应继续放在 `scripts/incubator/cultivation/` 中
