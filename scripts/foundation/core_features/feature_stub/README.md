# Foundation — Feature Stub 功能未接入提示

## 当前职责

功能尚未接入时显示的兜底页面。当玩家点击一个未实现或缺少上下文的功能入口时，通过 FeatureStubPage 显示提示信息。

## 当前实际代码所在旧路径

- `scripts/ui/pages/feature_stub_page.gd` — FeatureStub 页面脚本
- `scenes/ui/pages/feature_stub_page.tscn` — FeatureStub 页面场景
- `scripts/foundation/feature/feature_stub_service.gd` — FeatureStub 服务逻辑
- `data/foundation/features/system/feature_stub/` — 功能元数据

## 未来迁移目标

将 FeatureStub 页面脚本迁入此目录，形成：

```text
scripts/foundation/core_features/feature_stub/
├── feature_stub_page.gd        # 从 scripts/ui/pages/ 迁入
└── README.md
```

注意：`feature_stub_service.gd` 保留在 `scripts/foundation/feature/` 中，因为它是 Foundation Feature 网关的一部分。

## 禁止新增业务逻辑

本目录只负责"功能未接入"的提示展示，不承载任何业务逻辑。
