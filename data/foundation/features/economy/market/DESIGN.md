# 市场交易 功能设计

## 1. 功能定位
属于 Economy 经济系统，入口来自底部导航。

## 2. 功能目标
在市场中买卖商品。

## 3. 入口
- route: economy.market
- page_id: market
- entry_sources: 底部导航、系统页面

## 4. 权限
所有玩家均可访问。

## 5. 数据结构
商品数据由 EconomySystem 管理。

## 6. 业务规则
价格受市场波动影响。

## 7. UI 要求
市场页面，含商品列表和买卖操作。

## 8. 验收路径
底部导航 -> 市场

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 无 Parse Error
