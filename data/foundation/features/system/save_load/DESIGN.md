# 存读档 功能设计

## 1. 功能定位
属于 Foundation 基础系统，入口来自系统页面。

## 2. 功能目标
允许玩家保存和读取游戏进度。

## 3. 入口
- route: system.save_load
- page_id: save_load
- entry_sources: system_page

## 4. 权限
所有玩家均可访问。

## 5. 数据结构
存档数据由 SaveManager 管理。

## 6. 业务规则
保存操作不可回退。

## 7. UI 要求
存读档页面，含存档槽位列表。

## 8. 验收路径
系统页面 -> 存读档

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 无 Parse Error
