# Family 家族系统

## 当前职责

家族信息、家族成员、家族仓库、家族住宅、家族私商入口、家规、继承、家族外交、家族产业份额。

## 系统归属规则

- 私商入口在 Family（`family.private_caravan`）
- 私商底层商队逻辑在 Economy（`scripts/economy/caravan/`）
- 私商护卫调动在 Military（`scripts/military/caravan_guard/`）

## 当前状态

- 目录刚创建，尚无业务脚本
- 家族相关 UI 当前在 `scripts/ui/pages/family_page.gd`
- 家族相关控制器在 `scripts/ui/controllers/family_business_controller.gd` 和 `scripts/ui/controllers/family_tabs_controller.gd`
- 功能元数据在 `data/foundation/features/family/` 下

## 未来迁移目标

```text
scripts/family/
├── family_service.gd           # 家族信息查询服务
├── family_member_service.gd    # 家族成员管理
├── family_permission_service.gd # 家族权限判断
└── README.md
```

## 禁止

- 不要在此处实现商队利润计算（归 Economy）
- 不要在此处实现护卫调动逻辑（归 Military）
