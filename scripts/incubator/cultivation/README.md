# 修仙系统 (Cultivation)

## 功能目标
修仙系统是仙凡三国游戏的特色系统，包含灵根、功法、仙门、秘境、丹药、炼器、灵石等。

## 当前状态
- implemented: false
- 状态: planned（计划中）
- 设计未稳定

## 当前入口
- feature_id: incubator.cultivation_entry
- route: incubator.cultivation_entry

## 当前文件清单
- scripts/incubator/cultivation/cultivation_stub_service.gd

## 依赖的正式系统
- Character（角色属性）
- Economy（灵石货币）
- Location（秘境地点）

## 建议未来归属
设计稳定后迁移到 scripts/cultivation/，route 改为 cultivation.*

## 当前完成度
0% - 仅有存根服务

## 尚未接入部分
- 灵根系统
- 功法系统
- 仙门系统
- 秘境系统
- 丹药系统
- 炼器系统
- 灵石系统

## 迁移建议
等待修仙系统设计文档完成后，按子系统逐步迁移：
1. 先迁移核心灵根/功法到 scripts/cultivation/
2. 再迁移仙门/秘境
3. 最后迁移丹药/炼器
