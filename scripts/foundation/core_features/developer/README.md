# Foundation — Developer 开发者模式

## 当前职责

开发者模式、调试器、调试命令、调试面板。为开发阶段提供调试入口和运行时检查工具。

## 当前实际代码所在旧路径

- `data/foundation/features/system/developer/` — 功能元数据
- `scripts/ui/pages/system_page.gd` — 系统页面（包含开发者模式入口）
- `scenes/ui/pages/system_page.tscn` — 系统页面场景
- 开发者调试相关逻辑当前散落在 system_page 中

## 未来迁移目标

将开发者调试相关服务迁入此目录，形成：

```text
scripts/foundation/core_features/developer/
├── developer_mode_service.gd  # 开发者模式开关和状态管理
├── debug_command_service.gd   # 调试命令处理
├── feature_audit_runner.gd     # FeatureAudit 运行入口
└── README.md
```

## 禁止新增业务逻辑

本目录只负责开发者工具和调试功能，不承载任何业务逻辑。
