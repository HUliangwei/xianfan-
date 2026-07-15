# 地点停留 功能设计

## 1. 功能定位
属于 Location 地点系统，封装在地点停留时的世界状态。

## 2. 功能目标
允许玩家在地点内点击停留，返回大地图等待时间流逝，再手动停止。

## 3. 入口
- route: location.stay
- page_id: feature_stub
- command_only: true
- entry_sources: location.scene、location.stay_card

## 4. 权限
默认可用。

## 5. 数据结构
写入 World.state.is_staying_at_location、stay_location_id、stay_started_day。

## 6. 业务规则
location.stay 是 command-only 功能。route 保留 `page_id=feature_stub` 用于缺上下文或直接调用兜底，正常点击由 game_shell 薄适配调用 `LocationStayService.start_stay`；停止按钮调用 `LocationStayService.stop_stay`。

## 7. UI 要求
地点卡片显示“停留”；大地图地点标记旁显示“停止停留”。

## 8. 验收路径
进入地点 -> 点击停留 -> 回到大地图 -> 停止停留。

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] FeatureStub 兜底存在
- [x] UI 入口存在
- [x] 概念百科能显示
