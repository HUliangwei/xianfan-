# 管家 AI 配置 功能设计

## 1. 功能定位
属于 Economy 经济系统，是产业管理的子功能。

## 2. 功能目标
配置产业管家 AI 的行为策略。

## 3. 入口
- route: economy.butler_ai
- page_id: industry
- entry_sources: economy.industry
- default_context: {"action": "butler_ai"}

## 4. 权限
需要指定有效的 npc_id。

## 5. 数据结构
AI 策略数据存储在 World.state 中。

## 6. 业务规则
通过 action=butler_ai 参数切换到管家 AI 配置界面。

## 7. UI 要求
产业管理页面的管家 AI 配置界面。

## 8. 验收路径
产业管理 -> 管家 AI

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 缺少 npc_id 时进入 FeatureStub
- [x] 无 Parse Error
