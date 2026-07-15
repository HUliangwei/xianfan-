# 专属 NPC 互动 功能设计

## 1. 功能定位
属于 Character 角色系统，是角色详情的延伸功能。

## 2. 功能目标
与专属 NPC 互动，包括任务、送礼、武斗、智斗等。

## 3. 入口
- route: character.service_npc
- page_id: service_npc
- entry_sources: character.detail

## 4. 权限
需要指定有效的 npc_id。

## 5. 数据结构
NPC 数据存储在 World.state 中。

## 6. 业务规则
通过 npc_id 参数打开对应的 NPC 互动面板。

## 7. UI 要求
专属 NPC 互动面板。

## 8. 验收路径
角色详情 -> 专属 NPC 互动

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 缺少 npc_id 时进入 FeatureStub
- [x] 无 Parse Error
