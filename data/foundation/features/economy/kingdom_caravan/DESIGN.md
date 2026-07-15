# 王国官商 功能设计

## 1. 功能定位
属于 Economy 经济系统，是王国系统的子功能。

## 2. 功能目标
管理王国官方商队，进行跨地区贸易。

## 3. 入口
- route: economy.kingdom_caravan
- page_id: caravan
- entry_sources: kingdom.info

## 4. 权限
需要指定有效的 kingdom_id。

## 5. 数据结构
商队数据存储在 World.state 中。

## 6. 业务规则
通过 kingdom_id 参数打开对应王国的官商页面。

## 7. UI 要求
商队页面，显示王国官商列表。

## 8. 验收路径
王国信息 -> 官商

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 缺少 kingdom_id 时进入 FeatureStub
- [x] 无 Parse Error
