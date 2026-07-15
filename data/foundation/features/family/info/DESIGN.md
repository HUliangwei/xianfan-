# 家族信息 功能设计

## 1. 功能定位
属于 Family 家族系统，入口来自底部导航。

## 2. 功能目标
查看和管理家族信息。

## 3. 入口
- route: family.info
- page_id: family
- entry_sources: 底部导航、系统页面

## 4. 权限
需要指定有效的 family_id。

## 5. 数据结构
家族数据存储在 World.state 中。

## 6. 业务规则
玩家只能查看自己家族的信息。

## 7. UI 要求
家族页面，含成员、仓库、私商标签页。

## 8. 验收路径
底部导航 -> 家族

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 无 Parse Error
