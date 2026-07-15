# Intel 情报系统

## 当前职责

情报只读逻辑、概念百科、总览数据组装。情报系统以只读为主，需要进入管理功能时必须通过 `Foundation.open_feature`。

## 系统归属规则

- 情报系统只做只读数据组装
- 需要进入管理功能时，必须通过 `Foundation.open_feature`
- 概念百科必须从 Feature Metadata（`data/foundation/features/**/feature.json`）读取功能说明，不允许手写一份脱节数据

## 当前状态

- 目录刚创建，尚无业务脚本
- 情报相关 UI 当前在 `scripts/ui/pages/intel_page.gd`
- 情报相关控制器在 `scripts/ui/controllers/intel_codex_controller.gd`、`intel_data_controller.gd`、`intel_save_controller.gd`
- 功能元数据在 `data/foundation/features/intel/` 下

## 未来迁移目标

```text
scripts/intel/
├── intel_location_service.gd     # 情报-地点一览数据组装
├── intel_caravan_service.gd     # 情报-商队一览数据组装
├── intel_concept_service.gd      # 情报-概念百科（从 feature.json 读取）
├── intel_overview_service.gd     # 情报-总览数据组装
└── README.md
```

## 禁止

- 不要在此处实现写操作（如修改地点数据、修改商队数据）
- 不要手写一份与 feature.json 脱节的功能说明
