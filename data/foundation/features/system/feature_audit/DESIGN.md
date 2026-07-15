# system.feature_audit — 检查功能登记

## 概述
运行 Foundation FeatureAudit，检查所有功能路由、元数据、实现状态的完整性和一致性。

## 行为
- 从系统页面点击"检查功能登记"按钮触发
- 调用 `Foundation.audit_features()` 获取审计结果
- 以通知形式显示错误数、警告数、首个错误/警告信息

## 上下文
- `required_context`: 无
- `permission_rule`: 无（开发者推荐使用）

## 入口
- 系统页面 -> 检查功能登记按钮

## 验收标准
1. 能从系统页面触发审计
2. 审计结果以通知形式显示
3. 错误和警告条目可识别
