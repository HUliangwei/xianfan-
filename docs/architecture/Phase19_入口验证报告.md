# Phase 19：玩法入口逐项验证报告

> 生成时间：2026-06-27

## 统计摘要

| 指标 | 数量 |
|------|------|
| 总计功能 | 39 |
| 已实现（真页面） | 33 |
| 已实现（FeatureStub） | 1 |
| 已实现但无入口 | 0 |
| 规划中 | 5 |

## 已实现功能（真页面）

| full_id | display_name | page_id | entry_sources | entry_points |
|---------|-------------|---------|---------------|-------------|
| `character.detail` | 角色详情 | `character` | 任意 NPC 条目, 情报页 | NPC 卡片, 情报页 |
| `character.service_npc` | 专属 NPC 互动 | `service_npc` | character.detail | 角色详情 |
| `companions.pet_capture` | 宠物捕捉 | `pet` | location.scene, intel.concept | 野外场景, 宠物图鉴 |
| `economy.auction` | 拍卖行 | `auction` | 底栏, 系统页面 | 底部导航, 拍卖行按钮 |
| `economy.butler_ai` | 管家 AI 配置 | `industry` | economy.industry | 产业管理 |
| `economy.family_caravan` | 家族私商 | `caravan` | family.info | 家族信息 |
| `economy.industry` | 产业管理 | `industry` | 底栏, 系统页面 | 底部导航, 产业按钮 |
| `economy.industry_blueprints` | 产业蓝图 | `industry` | economy.industry | 产业管理 |
| `economy.kingdom_caravan` | 王国官商 | `caravan` | kingdom.info | 王国信息 |
| `economy.line_upgrade` | 产线升级 | `industry` | economy.industry | 产业管理 |
| `economy.location_tax` | 地点税收 | `location_service` | - | 地点服务 |
| `economy.location_warehouse` | 地点仓库 | `location_service` | location.service | 地点服务 |
| `economy.market` | 市场交易 | `market` | 底栏, 系统页面 | 底部导航, 市场按钮 |
| `economy.village_production` | 村庄资源点 | `intel` | intel.location_overview, location.service | - |
| `family.info` | 家族信息 | `family` | 底栏, 系统页面 | 底部导航, 家族按钮 |
| `family.private_caravan` | 家族私商 | `caravan` | family.info | - |
| `intel.concept` | 概念百科 | `intel` | 底栏, 系统页面 | 底部导航, 情报按钮 |
| `intel.location_overview` | 地点一览 | `intel` | intel.concept | - |
| `intel.npc_residence` | NPC 住宅情报 | `intel` | intel.concept | 情报页 |
| `intel.player_home` | 玩家住宅情报 | `intel` | intel.concept | 情报页 |
| `intel.soldier_recruit` | 士兵招募情报 | `intel` | intel.concept | 情报页 |
| `kingdom.info` | 王国信息 | `kingdom` | 底栏, 系统页面 | 底部导航, 王国按钮 |
| `kingdom.official_caravan` | 王国官商 | `caravan` | kingdom.info | - |
| `location.info` | 地点信息 | `location_service` | - | 地点服务 |
| `location.service` | 地点服务面板 | `location_service` | 地点一览, 城管/村管 | 地点详情, 地点服务 |
| `location.villages` | 地点下辖村庄 | `location_service` | location.service, location.info | 地点服务, 地点信息 |
| `military.caravan_guard` | 商队护卫调整 | `military_transfer` | - | 官商管理, 私商管理 |
| `military.location_garrison` | 地点驻军管理 | `military_transfer` | - | 地点服务 |
| `military.soldier_recruit` | 士兵招募 | `military_transfer` | intel.soldier_recruit | - |
| `military.transfer` | 士兵调整 | `military_transfer` | - | 大地图队伍, 地点驻军, 商队护卫 |
| `system.environment` | 游戏环境参数 | `game_environment_page` | system.settings, system.menu | - |
| `system.save_load` | 存读档 | `save_load` | system_page | 系统页面 |
| `system.settings` | 设置 | `settings` | system_page | 系统页面 |

## 已实现功能（FeatureStub）

| full_id | display_name | entry_sources | entry_points |
|---------|-------------|---------------|-------------|
| `system.feature_stub` | 功能未接入提示 | FeatureGateway | 自动 |

## 规划中功能

| full_id | display_name | page_id |
|---------|-------------|---------|
| `incubator.cultivation_entry` | 修仙入口 | `—` |
| `incubator.secret_realm` | 秘境 | `—` |
| `incubator.sect` | 仙门 | `—` |
| `system.api_settings` | API 设置 | `settings` |
| `system.developer` | 开发者模式 | `system` |
