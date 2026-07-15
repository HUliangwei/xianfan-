# 史记 (chronicle.main)

## 功能概述
世界编年史页面，按年份记录世界重大事件、家族兴衰、王国更替、人物传奇等。

## UI 结构
- 年份列表（滚动）
- 事件条目：时间｜类型｜摘要
- 详情弹窗：完整事件描述

## 数据接口
- `World.get_chronicle_entries()`
- `World.get_chronicle_by_year(year)`

## 操作按钮
- 查看详情
- 筛选（按类型：战争/外交/家族/人物）
