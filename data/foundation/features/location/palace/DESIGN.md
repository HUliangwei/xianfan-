# 王宫界面 功能设计

## 1. 功能定位
属于 Location 地点系统，作为首都地点的王国办事小场景。

## 2. 功能目标
提供文官/武官展示、中庭宣见、奏对反馈和王国入口。

## 3. 入口
- route: location.palace
- page_id: palace_scene
- entry_sources: location.scene、location.palace_card

## 4. 权限
permission_rule: enter_palace。当前权限服务开发期放行。

## 5. 数据结构
读取 Kingdom.positions、NPC.location_id、kingdom.capital_location_id。

## 6. 业务规则
官员在首都时按钮可用；不在首都时禁用。召回写入 npc.target_location_id 与 npc.recall_until_day。

## 7. UI 要求
不生成王宫图片，用 UI 容器和文字模型占位。

## 8. 验收路径
进入首都 -> 王宫卡片 -> 王宫界面 -> 点击官员/命令按钮。

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 概念百科能显示
