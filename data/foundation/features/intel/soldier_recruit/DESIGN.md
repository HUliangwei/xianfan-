# 士兵招募情报 功能设计

## 1. 功能定位
属于 Intel 情报系统。

## 2. 功能目标
查看士兵招募信息和相关情报。

## 3. 入口
- route: intel.soldier_recruit
- page_id: intel
- entry_sources: intel.concept
- default_context: {"action": "soldier_recruit"}

## 4. 权限
需要世界初始化完成（后续实现）。

## 5. 数据结构
招募数据存储在 World.state 中。

## 6. 业务规则
通过 action=soldier_recruit 参数切换到招募标签页。

## 7. UI 要求
情报页面的招募标签页。

## 8. 验收路径
情报页 -> 士兵招募

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 无 Parse Error
