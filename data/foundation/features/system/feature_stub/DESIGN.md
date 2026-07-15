# 功能未接入提示 功能设计

## 1. 功能定位
属于 Foundation 基础系统，由 FeatureGateway 自动触发。

## 2. 功能目标
当功能无法正常打开时，显示兜底提示页面，避免无反应。

## 3. 入口
- route: system.feature_stub
- page_id: feature_stub
- entry_sources: FeatureGateway 自动触发

## 4. 权限
所有情况均可显示。

## 5. 数据结构
通过 context 传入 stub 信息：
- stub_system_id, stub_feature_id, stub_reason, stub_detail
- stub_page_id, stub_required_context, stub_received_context_keys, stub_permission_rule

## 6. 业务规则
任何功能打开失败都必须进入此页面。

## 7. UI 要求
- 显示功能名、所属系统、失败原因
- 开发者模式显示调试信息
- 返回按钮

## 8. 验收路径
任何未接入功能 -> 自动弹出

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在（自动触发）
- [x] 无 Parse Error
