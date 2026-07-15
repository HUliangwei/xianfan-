# 村庄郊外 功能设计

## 1. 功能定位
属于 Location 地点系统，是村庄探索玩法的最低可用入口。

## 2. 功能目标
用 16 格棋盘、投骰子和事件日志表达村庄郊外探索。

## 3. 入口
- route: location.outskirts
- page_id: village_outskirts
- entry_sources: location.scene、location.outskirts_card

## 4. 权限
默认可进入。

## 5. 数据结构
本轮短期状态存在页面脚本 `_run` 中，不写入存档。

## 6. 业务规则
宝箱、敌人、草药、野兽、商贩、陷阱、灵气异动、猎户、返回村口均有反馈。

## 7. UI 要求
不生成棋盘图片，用 GridContainer 和 PanelContainer 生成格子。

## 8. 验收路径
村庄 -> 郊外卡片 -> 投骰子 -> 事件日志更新。

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 概念百科能显示
