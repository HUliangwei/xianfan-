# API 设置 功能设计

## 1. 功能定位
属于 Foundation 基础系统，入口来自系统页面。

## 2. 功能目标
配置 AI 接口参数（DeepSeek API Key、模型选择、温度等）。

## 3. 入口
- route: system.api_settings
- page_id: settings
- entry_sources: system_page

## 4. 权限
所有玩家均可访问。

## 5. 数据结构
API 配置存储在本地。

## 6. 业务规则
修改后立即生效。

## 7. UI 要求
AI 设置面板，含 API Key 输入、模型选择、参数滑条。

## 8. 验收路径
系统页面 -> API 设置

## 9. 完成标准
- [x] feature.json 已登记
- [x] route 已登记
- [ ] page_id 已注册（共用 settings 页面）
- [ ] UI 入口存在
- [ ] 无 Parse Error
