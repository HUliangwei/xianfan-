# 士兵调整界面

## 概述
统一 MilitaryTransferPage，支持玩家队伍、地点驻军、商队护卫之间的士兵调动。

## 页面布局
- 左栏 + 中间详情 + 右栏
- 左右栏使用 MilitaryRosterPanel 组件
- 中间详情显示兵种模型、装备栏、属性、数量滑条、调动按钮

## 入口
1. 大地图点击队伍 → 左栏=解散，右栏=玩家队伍
2. 地点驻军入口 → 左栏=地点驻军，右栏=玩家队伍
3. 商队护卫入口 → 左栏=商队护卫，右栏=玩家队伍

## 规则
- player_team <-> location_garrison
- player_team <-> caravan_guard
- location_garrison <-> caravan_guard
- 普通士兵 -> disband
- 玩家和标准NPC不可解散
