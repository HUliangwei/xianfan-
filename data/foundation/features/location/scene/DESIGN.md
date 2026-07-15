# 地点小场景 功能设计

## 1. 功能定位
属于 Location 地点系统，是进入城镇/村庄后的统一现场交互层。

## 2. 功能目标
用顶部信息栏展示地点状态，用卡片进入王宫、城主府/村长家、市场、停留、招募、资源、郊外等子功能。

## 3. 入口
- route: location.scene
- page_id: location_scene
- entry_sources: world.enter_location、intel.location_overview

## 4. 权限
默认可进入。具体管理操作由子功能判断。

## 5. 数据结构
读取 World.state.locations、kingdoms、families、npcs、仓库、驻军和时间状态。

## 6. 业务规则
卡片由 LocationSceneCardService 生成；信息栏由 LocationInfoBarService 生成；跨系统跳转通过 action_requested 交给 Foundation。

## 7. UI 要求
不生成图片，背景和模型先用 PanelContainer、Label、ColorRect 等占位。

## 8. 验收路径
进入城镇或村庄 -> 打开地点小场景 -> 点击卡片进入对应功能。

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [x] page_id 已注册
- [x] UI 入口存在
- [x] 概念百科能显示
