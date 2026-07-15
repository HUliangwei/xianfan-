# 角色模型占位说明

本目录先放 Godot 可导入的 `.gltf` 占位模型，路径稳定后再替换正式资产。

## 当前占位文件

- `res://assets/models/player/player_placeholder.gltf`：玩家许玄占位人形。
- `res://assets/models/npcs/npc_male_placeholder.gltf`：男性 NPC 通用占位。
- `res://assets/models/npcs/npc_female_placeholder.gltf`：女性 NPC 通用占位。
- `res://assets/models/npcs/npc_taoist_placeholder.gltf`：修仙/道人 NPC 通用占位。

## 正式模型获取建议

1. 使用 VRoid Studio、MakeHuman 或 Blender Human Generator 制作低面数人形，导出 `.glb` 或 `.gltf`。
2. 从合法授权资源库获取模型，例如 Kenney、Quaternius、Sketchfab CC0/CC-BY、Itch.io asset pack。下载前确认商用/改编许可。
3. AI 生成角色图后，可用 Blender 手工建低模，或用 Meshy、Tripo、Rodin 等 3D 生成服务出 `.glb`，再在 Blender 中清理拓扑、缩放、材质和骨骼。
4. Godot 4 推荐优先使用 `.glb`，正式文件可替换同名占位文件，或在 NPC 数据里的 `model` 字段改成新路径。
5. 后续若要动作动画，统一采用 Godot Humanoid/AnimationTree 或 Mixamo 兼容骨骼；占位文件暂不带骨骼。

## 导入检查

- 模型单位应控制在 1.8 到 2.2 米左右。
- 朝向建议面向 Godot 的 -Z 方向。
- 贴图放在模型同目录或 `assets/models/textures/`。
- 文件名使用英文和下划线，避免导出工具对中文路径处理不稳定。
