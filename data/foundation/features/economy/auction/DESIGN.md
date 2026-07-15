# 拍卖行 功能设计

## 1. 功能定位
属于 Economy 经济系统，入口来自底部导航。

## 2. 功能目标
在拍卖行中竞拍和出售物品。

## 3. 入口
- route: economy.auction
- page_id: auction
- entry_sources: 底部导航、系统页面

## 4. 权限
所有玩家均可访问。

## 5. 数据结构
拍卖数据由 EconomySystem 管理。

## 6. 业务规则
竞拍价格不得低于起拍价。

## 7. UI 要求
拍卖行页面，含物品列表和竞拍/出售操作。

## 8. 验收路径
底部导航 -> 拍卖行

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 无 Parse Error
