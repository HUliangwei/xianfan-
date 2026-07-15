# 产线升级 功能设计

## 1. 功能定位
属于 Economy 经济系统，是产业管理的子功能。

## 2. 功能目标
升级产业产线。

## 3. 入口
- route: economy.line_upgrade
- page_id: industry
- entry_sources: economy.industry
- default_context: {"action": "line_upgrade"}

## 4. 权限
需要指定有效的 industry_id。

## 5. 数据结构
产线数据存储在 World.state 中。

## 6. 业务规则
通过 action=line_upgrade 参数切换到产线升级界面。

## 7. UI 要求
产业管理页面的产线升级界面。

## 8. 验收路径
产业管理 -> 产线升级

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 缺少 industry_id 时进入 FeatureStub
- [x] 无 Parse Error
