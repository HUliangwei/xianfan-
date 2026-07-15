# Godot 插件整理安装报告

## 当前保留并启用

- `anim_sheet`: AnimSheet - SpriteSheet to Animation
- `antialiased_line2d`: Antialiased Line2D
- `event_audio`: EventAudio
- `godot_mcp`: Godot MCP Server（已修复为 headless/import 不自动启动）
- `health_hitbox_hurtbox`: Health, HitBoxes, HurtBoxes, and HitScans
- `rmsmartshape`: SmartShape2D
- `sprouty_dialogs`: Sprouty Dialogs
- `zylann.hterrain`: Heightmap Terrain

## 已直接移除

- `beehave`: 退出时触发 `Capture not registered: 'beehave'`
- `dialogic`: Godot 4.7 导入时出现解析/类型推断错误
- `godot-sqlite`: 缺少 Windows GDExtension 二进制库
- `maaacks_menus_template`: 示例脚本引用缺失的 `MainMenu`
- `net.yarvis.pixel_pen`: 缺少 Windows GDExtension 二进制库
- `phantom_camera`: 缺少 `PhantomCameraManager` 单例
- `ui_design_tool`: 导入时 UI 节点为空

## 验证结果

- `addons/` 现在只保留 8 个 Godot 可识别插件目录。
- `project.godot` 的 `[editor_plugins]` 已同步为 8 个启用插件。
- 重新导入未发现插件脚本错误；普通 headless 启动仅剩 Godot 退出时常见 RID/ObjectDB 泄漏警告，不再出现插件解析、GDExtension、autoload 或单例错误。
