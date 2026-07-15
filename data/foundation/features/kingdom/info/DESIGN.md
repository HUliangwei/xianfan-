# 王国信息 功能设计

## 1. 功能定位
属于 Kingdom 王国系统，入口来自底部导航。

## 2. 功能目标
查看王国信息、官职、政策等。

## 3. 入口
- route: kingdom.info
- page_id: kingdom
- entry_sources: 底部导航、系统页面

## 4. 权限
需要指定有效的 kingdom_id。

## 5. 数据结构
王国数据存储在 World.state 中。

## 6. 业务规则
玩家可以查看自己所在王国的信息。

## 7. UI 要求
王国页面，含信息、官职、政策标签页。

## 8. 验收路径
底部导航 -> 王国

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 无 Parse Error
