# Incubator 待归类孵化区

## 用途
存放尚未确定系统归属、尚未稳定设计的新功能。

## 规则
- 不确定归属的新功能，先放这里。
- Foundation 只负责登记和打开 Incubator 功能。
- 等设计稳定后，再迁移到 Economy / Military / Character / Location / Cultivation 等正式系统。

## 每个子功能必须包含
- README.md：说明功能目标、当前入口、文件清单、依赖、建议归属
- feature.json 和 DESIGN.md：在 data/foundation/features/incubator/ 下
- 对应的 route 登记：在 scripts/foundation/routes/incubator_routes.gd 中

## 当前功能
- cultivation_entry：修仙入口（未接入）
- sect：仙门（未接入）
- secret_realm：秘境（未接入）
