# 概念百科 功能设计

## 1. 功能定位
属于 Intel 情报系统，入口来自底部导航。

## 2. 功能目标
查看游戏中的系统功能说明和概念介绍。

## 3. 入口
- route: intel.concept
- page_id: intel
- entry_sources: 底部导航、系统页面

## 4. 权限
所有玩家均可访问。

## 5. 数据结构
功能说明从 data/foundation/features/**/feature.json 读取。

## 6. 业务规则
概念百科必须从 feature.json 读取，不允许手写脱节数据。

## 7. UI 要求
情报页面，含系统功能分类展示。

## 8. 验收路径
底部导航 -> 情报 -> 概念百科

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 概念百科能显示（待接入）
- [x] 无 Parse Error
