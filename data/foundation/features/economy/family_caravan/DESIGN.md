# 家族私商 功能设计

## 1. 功能定位
属于 Economy 经济系统，是家族系统的子功能。

## 2. 功能目标
管理家族私人商队，进行独立贸易。

## 3. 入口
- route: economy.family_caravan
- page_id: caravan
- entry_sources: family.info

## 4. 权限
需要指定有效的 family_id。

## 5. 数据结构
商队数据存储在 World.state 中。

## 6. 业务规则
通过 family_id 参数打开对应家族的私商页面。

## 7. UI 要求
商队页面，显示家族私商列表。

## 8. 验收路径
家族信息 -> 私商

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 缺少 family_id 时进入 FeatureStub
- [x] 无 Parse Error
