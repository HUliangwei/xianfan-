# 仙凡三国 (Xianfan Sanguo) — 游戏代码完整介绍

> **引擎**: Godot 4.7 | **渲染器**: Forward Plus | **物理**: Jolt Physics | **入口场景**: `game_shell.tscn`
> **Autoload 单例**: EventBus, DataManager, SaveManager, World, Game, AudioManager
> **总文件数**: 1370个（排除 .import/.uid/二进制自动生成文件）

---

## 一、项目概述

「仙凡三国」是一款基于 Godot 4 引擎的三国题材策略模拟游戏。玩家扮演主角许玄，在一个融合了历史与仙侠元素的三国世界中，进行地图探索、城镇管理、市场交易、家族经营、王国政治、NPC 交互、宠物捕获、战争战斗等活动。

游戏采用 **2D UI 为主 + 3D 场景占位** 的混合架构，拥有完整的页面路由系统、模块化 UI 组件库、世界模拟系统（经济/外交/生命周期/事件）以及 AI 集成（DeepSeek 对话）。

---

## 二、完整文件树

```text
project/
├── .editorconfig
├── .gitattributes
├── .gitignore
├── GAME_CODE_INTRODUCTION.md
├── PLUGIN_INSTALL_REPORT.md
├── default_bus_layout.tres
├── icon.svg
├── project.godot
├── addons
│   ├── anim_sheet
│   │   ├── export_utils.gd
│   │   ├── github_icon.svg
│   │   ├── grid_detector_utils.gd
│   │   ├── icon.svg
│   │   ├── image_scanner.gd
│   │   ├── info_panel.gd
│   │   ├── naming_view_manager.gd
│   │   ├── plugin.cfg
│   │   ├── plugin.gd
│   │   ├── tiled_scanner_window.gd
│   │   ├── tiled_scanner_window.gd.backup
│   │   ├── tiled_scanner_window.tscn
│   │   ├── tree_manager.gd
│   │   └── components
│   │       ├── animated_preview.gd
│   │       ├── animated_preview.tscn
│   │       ├── animation_name_cell.gd
│   │       ├── animation_name_cell.tscn
│   │       ├── animation_preview_container.gd
│   │       ├── animation_preview_container.tscn
│   │       ├── info_header.gd
│   │       ├── info_header.tscn
│   │       ├── info_item.gd
│   │       └── info_item.tscn
│   ├── antialiased_line2d
│   │   ├── LICENSE.md
│   │   ├── antialiased_line2d.gd
│   │   ├── antialiased_line2d.svg
│   │   ├── antialiased_polygon2d.gd
│   │   ├── antialiased_polygon2d.svg
│   │   ├── antialiased_regular_polygon2d.gd
│   │   ├── antialiased_regular_polygon2d.svg
│   │   ├── plugin.cfg
│   │   ├── plugin.gd
│   │   └── texture.gd
│   ├── event_audio
│   │   ├── EventAudio.cs
│   │   ├── event_audio.gd
│   │   ├── icon.png
│   │   ├── icon.png.import~RF6edeb79.TMP
│   │   ├── plugin.cfg
│   │   ├── plugin.gd
│   │   ├── example
│   │   │   ├── ExampleEmitter3D.cs
│   │   │   ├── csharp_example_3D.tscn
│   │   │   ├── example2D.tscn
│   │   │   ├── example3D.tscn
│   │   │   ├── example_audio_bank.tres
│   │   │   ├── example_emitter_2d.gd
│   │   │   ├── example_emitter_3d.gd
│   │   │   ├── example_ui.tscn
│   │   │   └── sounds
│   │   │       ├── laser1.wav
│   │   │       ├── laser2.wav
│   │   │       ├── loop.wav
│   │   │       ├── shot1.wav
│   │   │       └── shot2.wav
│   │   ├── icons
│   │   │   ├── Add.svg
│   │   │   ├── Close.svg
│   │   │   ├── Play.svg
│   │   │   ├── RandomNumberGenerator.svg
│   │   │   ├── Remove.svg
│   │   │   └── Tools.svg
│   │   ├── scenes
│   │   │   ├── bank_line.tscn
│   │   │   ├── bank_resource_line.tscn
│   │   │   └── event_audio_autoload.tscn
│   │   └── src
│   │       ├── ea_editor_tools.gd
│   │       ├── ea_event.gd
│   │       ├── ea_event_bank.gd
│   │       ├── ea_event_bank_inspector.gd
│   │       ├── ea_event_bank_mounter.gd
│   │       ├── ea_event_bank_property.gd
│   │       ├── ea_event_edit_control.gd
│   │       ├── ea_event_playback_settings.gd
│   │       └── ea_stream_edit_control.gd
│   ├── health_hitbox_hurtbox
│   │   ├── LICENSE
│   │   ├── README.md
│   │   ├── plugin.cfg
│   │   ├── plugin.gd
│   │   ├── 2d
│   │   │   ├── hit_box_2d
│   │   │   │   ├── basic_hit_box_2d.gd
│   │   │   │   ├── hit_box_2d.gd
│   │   │   │   └── hit_box_2d.svg
│   │   │   ├── hit_scan_2d
│   │   │   │   ├── basic_hit_scan_2d.gd
│   │   │   │   ├── hit_scan_2d.gd
│   │   │   │   └── hit_scan_2d.svg
│   │   │   └── hurt_box_2d
│   │   │       ├── basic_hurt_box_2d.gd
│   │   │       ├── hurt_box_2d.gd
│   │   │       └── hurt_box_2d.svg
│   │   ├── 3d
│   │   │   ├── hit_box_3d
│   │   │   │   ├── basic_hit_box_3d.gd
│   │   │   │   ├── hit_box_3d.gd
│   │   │   │   └── hit_box_3d.svg
│   │   │   ├── hit_scan_3d
│   │   │   │   ├── basic_hit_scan_3d.gd
│   │   │   │   ├── hit_scan_3d.gd
│   │   │   │   └── hit_scan_3d.svg
│   │   │   └── hurt_box_3d
│   │   │       ├── basic_hurt_box_3d.gd
│   │   │       ├── hurt_box_3d.gd
│   │   │       └── hurt_box_3d.svg
│   │   ├── health
│   │   │   ├── health.gd
│   │   │   └── health.svg
│   │   └── resources
│   │       ├── health_action.gd
│   │       ├── health_action_type.gd
│   │       ├── health_modified_action.gd
│   │       └── health_modifier.gd
│   ├── limboai
│   │   ├── LICENSE.md
│   │   ├── LOGO_LICENSE.md
│   │   ├── README.md
│   │   ├── plugin.cfg
│   │   ├── version.txt
│   │   └── icons
│   │       ├── BTAction.svg
│   │       ├── BTAlwaysFail.svg
│   │       ├── BTAlwaysSucceed.svg
│   │       ├── BTAwaitAnimation.svg
│   │       ├── BTCallMethod.svg
│   │       ├── BTCheckAgentProperty.svg
│   │       ├── BTCheckTrigger.svg
│   │       ├── BTCheckVar.svg
│   │       ├── BTComment.svg
│   │       ├── BTCondition.svg
│   │       ├── BTConsolePrint.svg
│   │       ├── BTCooldown.svg
│   │       ├── BTDecorator.svg
│   │       ├── BTDelay.svg
│   │       ├── BTDynamicSelector.svg
│   │       ├── BTDynamicSequence.svg
│   │       ├── BTEvaluateExpression.svg
│   │       ├── BTFail.svg
│   │       ├── BTForEach.svg
│   │       ├── BTInvert.svg
│   │       ├── BTNewScope.svg
│   │       ├── BTParallel.svg
│   │       ├── BTPauseAnimation.svg
│   │       ├── BTPlayAnimation.svg
│   │       ├── BTPlayer.svg
│   │       ├── BTProbability.svg
│   │       ├── BTProbabilitySelector.svg
│   │       ├── BTRandomSelector.svg
│   │       ├── BTRandomSequence.svg
│   │       ├── BTRandomWait.svg
│   │       ├── BTRepeat.svg
│   │       ├── BTRepeatUntilFailure.svg
│   │       ├── BTRepeatUntilSuccess.svg
│   │       ├── BTRunLimit.svg
│   │       ├── BTSelector.svg
│   │       ├── BTSequence.svg
│   │       ├── BTSetAgentProperty.svg
│   │       ├── BTSetVar.svg
│   │       ├── BTState.svg
│   │       ├── BTStopAnimation.svg
│   │       ├── BTSubtree.svg
│   │       ├── BTTimeLimit.svg
│   │       ├── BTWait.svg
│   │       ├── BTWaitTicks.svg
│   │       ├── BehaviorTree.svg
│   │       ├── BehaviorTreeView.svg
│   │       ├── BlackboardPlan.svg
│   │       ├── LimboAI.svg
│   │       ├── LimboDeselectAll.svg
│   │       ├── LimboEditBlackboard.svg
│   │       ├── LimboExtraBlackboard.svg
│   │       ├── LimboExtraClock.svg
│   │       ├── LimboExtraVariable.svg
│   │       ├── LimboExtractSubtree.svg
│   │       ├── LimboHSM.svg
│   │       ├── LimboPercent.svg
│   │       ├── LimboSelectAll.svg
│   │       ├── LimboState.svg
│   │       ├── LimboVarAdd.svg
│   │       ├── LimboVarEmpty.svg
│   │       ├── LimboVarError.svg
│   │       ├── LimboVarExists.svg
│   │       ├── LimboVarNotFound.svg
│   │       └── LimboVarPrivate.svg
│   ├── rmsmartshape
│   │   ├── asset_library_icon-new.png
│   │   ├── asset_library_icon.png
│   │   ├── collision_gen.gd
│   │   ├── common_functions.gd
│   │   ├── normal_range.gd
│   │   ├── plugin.cfg
│   │   ├── plugin.gd
│   │   ├── plugin_functionality.gd
│   │   ├── shape_renderer.gd
│   │   ├── strings.gd
│   │   ├── version_transition.gd
│   │   ├── vertex_properties.gd
│   │   ├── actions
│   │   │   ├── action.gd
│   │   │   ├── action_add_collision_nodes.gd
│   │   │   ├── action_add_point.gd
│   │   │   ├── action_close_shape.gd
│   │   │   ├── action_cut_edge.gd
│   │   │   ├── action_delete_control_point.gd
│   │   │   ├── action_delete_point.gd
│   │   │   ├── action_delete_points.gd
│   │   │   ├── action_invert_orientation.gd
│   │   │   ├── action_make_shape_unique.gd
│   │   │   ├── action_move_control_points.gd
│   │   │   ├── action_move_verticies.gd
│   │   │   ├── action_open_shape.gd
│   │   │   ├── action_set_pivot.gd
│   │   │   ├── action_split_curve.gd
│   │   │   └── action_split_shape.gd
│   │   ├── assets
│   │   │   ├── Anchor.svg
│   │   │   ├── CenterView.svg
│   │   │   ├── InterpLinear.svg
│   │   │   ├── SourceCodeVariable-Roman.ttf
│   │   │   ├── closed_shape.png
│   │   │   ├── freehand.png
│   │   │   ├── icon.png
│   │   │   ├── icon_collision_polygon_2d.svg
│   │   │   ├── icon_curve_create.svg
│   │   │   ├── icon_curve_delete.svg
│   │   │   ├── icon_curve_edit.svg
│   │   │   ├── icon_editor_freehand.svg
│   │   │   ├── icon_editor_handle.svg
│   │   │   ├── icon_editor_handle_add.svg
│   │   │   ├── icon_editor_handle_bezier.svg
│   │   │   ├── icon_editor_handle_control.svg
│   │   │   ├── icon_editor_handle_selected.svg
│   │   │   ├── icon_editor_position.svg
│   │   │   ├── icon_editor_snap.svg
│   │   │   ├── light1-1.png
│   │   │   ├── meta_shape.png
│   │   │   └── open_shape.png
│   │   ├── documentation
│   │   │   ├── .gdignore
│   │   │   ├── Controls.md
│   │   │   ├── FAQ.md
│   │   │   ├── Godot4.md
│   │   │   ├── Install.md
│   │   │   ├── Normals.md
│   │   │   ├── Quickstart.md
│   │   │   ├── Resources.md
│   │   │   ├── Shapes.md
│   │   │   ├── Toolbar.md
│   │   │   ├── VersionHistory.md
│   │   │   └── imgs
│   │   │       ├── AngleExplaination.png
│   │   │       ├── EdgeEdit-MaterialOverride.png
│   │   │       ├── EdgeEdit-NoRender.png
│   │   │       ├── Inpsector-EdgeMaterial.png
│   │   │       ├── Inpsector-EdgeMaterialCornerOuter.png
│   │   │       ├── Inpsector-EdgeMaterials2.png
│   │   │       ├── Inpsector-EdgeMaterialsNormalRange.png
│   │   │       ├── NewNode-SS2D_Nodes.png
│   │   │       ├── NormalColors.png
│   │   │       ├── NormalCorrect.png
│   │   │       ├── NormalWrong.png
│   │   │       ├── PluginActivate.png
│   │   │       ├── ShapeClosed-FillTextured.png
│   │   │       ├── ShapeClosed-Untextured.png
│   │   │       ├── Toolbar-PointEdit.png
│   │   │       ├── canvas-item-repeat.png
│   │   │       ├── faq-texture-repeat-artifacts.png
│   │   │       ├── faq-texture-repeat-import.png
│   │   │       ├── faq-texture-repeat.png
│   │   │       ├── godot4-assign-normal-tex.png
│   │   │       ├── godot4-create-texture-res.png
│   │   │       ├── godot4-make-points-unique.png
│   │   │       ├── grass-corner-inner.png
│   │   │       ├── grass-corner-outer.png
│   │   │       ├── grass-taper-left.png
│   │   │       ├── grass-taper-right.png
│   │   │       ├── grass.png
│   │   │       ├── icon_edge.png
│   │   │       ├── sample.gif
│   │   │       ├── sample.png
│   │   │       └── smartshape_textures_breakdown.png
│   │   ├── editors
│   │   │   ├── action_property_inspector_plugin.gd
│   │   │   ├── normal_range_inspector_plugin.gd
│   │   │   └── NormalRangeEditor
│   │   │       ├── NormalRangeEditor.gd
│   │   │       ├── NormalRangeEditor.tscn
│   │   │       ├── NormalRangeEditorProperty.gd
│   │   │       ├── over_texture.png
│   │   │       ├── progress_texture.png
│   │   │       └── under_texture.png
│   │   ├── lib
│   │   │   ├── tesselation_vertex_mapping.gd
│   │   │   └── tuple.gd
│   │   ├── materials
│   │   │   ├── edge_material.gd
│   │   │   ├── edge_material_metadata.gd
│   │   │   └── shape_material.gd
│   │   ├── scenes
│   │   │   ├── GUI_Edge_InfoPanel.gd
│   │   │   ├── GUI_Edge_InfoPanel.tscn
│   │   │   ├── GUI_InfoPanel.gd
│   │   │   ├── GUI_InfoPanel.tscn
│   │   │   ├── SnapPopup.gd
│   │   │   └── SnapPopup.tscn
│   │   ├── shapes
│   │   │   ├── edge.gd
│   │   │   ├── index_map.gd
│   │   │   ├── mesh.gd
│   │   │   ├── point.gd
│   │   │   ├── point_array.gd
│   │   │   ├── quad.gd
│   │   │   ├── shape.gd
│   │   │   ├── shape_anchor.gd
│   │   │   ├── shape_closed.gd
│   │   │   └── shape_open.gd
│   │   └── tools
│   │       ├── collision_tool.gd
│   │       └── editor_tool.gd
│   ├── sprouty_dialogs
│   │   ├── LICENSE
│   │   ├── plugin.cfg
│   │   ├── plugin.gd
│   │   ├── sprouty_dialogs_manager.gd
│   │   ├── editor
│   │   │   ├── about_panel.tscn
│   │   │   ├── editor.tscn
│   │   │   ├── update_panel.tscn
│   │   │   ├── components
│   │   │   │   ├── array_field.tscn
│   │   │   │   ├── array_field_item.tscn
│   │   │   │   ├── combo_box.tscn
│   │   │   │   ├── conditions_container.tscn
│   │   │   │   ├── dictionary_field.tscn
│   │   │   │   ├── dictionary_field_item.tscn
│   │   │   │   ├── expandable_text_box.tscn
│   │   │   │   ├── file_field.tscn
│   │   │   │   ├── option_container.tscn
│   │   │   │   ├── scene_field.tscn
│   │   │   │   ├── translation_box.tscn
│   │   │   │   ├── translation_line.tscn
│   │   │   │   ├── translations_container.tscn
│   │   │   │   └── scripts
│   │   │   │       ├── array_field.gd
│   │   │   │       ├── array_field_item.gd
│   │   │   │       ├── combo_box.gd
│   │   │   │       ├── conditions_container.gd
│   │   │   │       ├── dictionary_field.gd
│   │   │   │       ├── dictionary_field_item.gd
│   │   │   │       ├── expandable_text_box.gd
│   │   │   │       ├── file_field.gd
│   │   │   │       ├── option_container.gd
│   │   │   │       ├── resource_picker.gd
│   │   │   │       ├── scene_field.gd
│   │   │   │       ├── translation_box.gd
│   │   │   │       └── translations_container.gd
│   │   │   ├── icons
│   │   │   │   ├── Reload.svg
│   │   │   │   ├── add-char.svg
│   │   │   │   ├── add-dialog.svg
│   │   │   │   ├── character.svg
│   │   │   │   ├── csv_table.svg
│   │   │   │   ├── cursor-arrow.svg
│   │   │   │   ├── download.svg
│   │   │   │   ├── fast-forward.svg
│   │   │   │   ├── github.svg
│   │   │   │   ├── heart.svg
│   │   │   │   ├── plugin_icon.svg
│   │   │   │   ├── settings.svg
│   │   │   │   ├── translation.svg
│   │   │   │   ├── variable.svg
│   │   │   │   ├── warning.svg
│   │   │   │   ├── event_nodes
│   │   │   │   │   ├── callable.svg
│   │   │   │   │   ├── comment.svg
│   │   │   │   │   ├── condition.svg
│   │   │   │   │   ├── dialogue.svg
│   │   │   │   │   ├── jump_to.svg
│   │   │   │   │   ├── options.svg
│   │   │   │   │   ├── play.svg
│   │   │   │   │   ├── set-variable.svg
│   │   │   │   │   ├── signal.svg
│   │   │   │   │   ├── start.svg
│   │   │   │   │   └── wait.svg
│   │   │   │   ├── interactable
│   │   │   │   │   ├── collapse-down.svg
│   │   │   │   │   ├── collapse-left.svg
│   │   │   │   │   ├── collapse-right.svg
│   │   │   │   │   ├── collapse-up.svg
│   │   │   │   │   └── drag-handle.svg
│   │   │   │   ├── loading
│   │   │   │   │   ├── loading_animation.png
│   │   │   │   │   └── loading_animation.tres
│   │   │   │   ├── nodes
│   │   │   │   │   ├── dialog_box.svg
│   │   │   │   │   ├── dialog_option.svg
│   │   │   │   │   └── dialog_player.svg
│   │   │   │   └── text_editor
│   │   │   │       ├── ghost.svg
│   │   │   │       ├── if.svg
│   │   │   │       ├── image.svg
│   │   │   │       ├── link-simple.svg
│   │   │   │       ├── link.svg
│   │   │   │       ├── list-bullets.svg
│   │   │   │       ├── list-numbers.svg
│   │   │   │       ├── magic-wand.svg
│   │   │   │       ├── pulse.svg
│   │   │   │       ├── rainbow.svg
│   │   │   │       ├── repeat.svg
│   │   │   │       ├── shake.svg
│   │   │   │       ├── strikethrough.svg
│   │   │   │       ├── tag.svg
│   │   │   │       ├── text-align-center.svg
│   │   │   │       ├── text-align-justify.svg
│   │   │   │       ├── text-align-left.svg
│   │   │   │       ├── text-align-right.svg
│   │   │   │       ├── text-bg-color.svg
│   │   │   │       ├── text-bold.svg
│   │   │   │       ├── text-centered.svg
│   │   │   │       ├── text-color.svg
│   │   │   │       ├── text-font.svg
│   │   │   │       ├── text-italic.svg
│   │   │   │       ├── text-left.svg
│   │   │   │       ├── text-outline.svg
│   │   │   │       ├── text-right.svg
│   │   │   │       ├── text-strikethrough.svg
│   │   │   │       ├── text-underline.svg
│   │   │   │       ├── text.svg
│   │   │   │       ├── tornado.svg
│   │   │   │       ├── typing_speed.svg
│   │   │   │       ├── underline.svg
│   │   │   │       └── waves.svg
│   │   │   ├── modules
│   │   │   │   ├── characters
│   │   │   │   │   ├── character_editor.tscn
│   │   │   │   │   ├── character_panel.tscn
│   │   │   │   │   ├── portrait_editor.tscn
│   │   │   │   │   └── scripts
│   │   │   │   │       ├── character_editor.gd
│   │   │   │   │       ├── character_panel.gd
│   │   │   │   │       ├── portrait_editor.gd
│   │   │   │   │       ├── portrait_export_properties.gd
│   │   │   │   │       ├── portrait_transform_settings.gd
│   │   │   │   │       └── portrait_tree.gd
│   │   │   │   ├── file_manager
│   │   │   │   │   ├── file_manager.tscn
│   │   │   │   │   └── scripts
│   │   │   │   │       ├── file_list_manager.gd
│   │   │   │   │       └── file_manager.gd
│   │   │   │   ├── graph_editor
│   │   │   │   │   ├── dialogue_panel.tscn
│   │   │   │   │   ├── graph_editor.tscn
│   │   │   │   │   ├── alerts
│   │   │   │   │   │   ├── error_alert.tscn
│   │   │   │   │   │   ├── warning_alert.tscn
│   │   │   │   │   │   └── scripts
│   │   │   │   │   │       ├── alert_controller.gd
│   │   │   │   │   │       └── graph_alert.gd
│   │   │   │   │   └── scripts
│   │   │   │   │       ├── dialogue_panel.gd
│   │   │   │   │       ├── graph_editor.gd
│   │   │   │   │       └── graph_toolbar.gd
│   │   │   │   ├── settings
│   │   │   │   │   ├── general_settings.tscn
│   │   │   │   │   ├── settings_panel.tscn
│   │   │   │   │   ├── text_settings.tscn
│   │   │   │   │   ├── translation_settings.tscn
│   │   │   │   │   ├── components
│   │   │   │   │   │   ├── locale_field.tscn
│   │   │   │   │   │   ├── locales_selector.tscn
│   │   │   │   │   │   └── scripts
│   │   │   │   │   │       ├── locale_field.gd
│   │   │   │   │   │       └── locales_selector.gd
│   │   │   │   │   └── scripts
│   │   │   │   │       ├── general_settings.gd
│   │   │   │   │       ├── settings_panel.gd
│   │   │   │   │       ├── text_settings.gd
│   │   │   │   │       └── translation_settings.gd
│   │   │   │   ├── text_editor
│   │   │   │   │   ├── text_editor.tscn
│   │   │   │   │   ├── text_highlighter.tres
│   │   │   │   │   └── scripts
│   │   │   │   │       ├── text_editor.gd
│   │   │   │   │       ├── text_editor_effects.gd
│   │   │   │   │       ├── text_editor_font_options.gd
│   │   │   │   │       ├── text_editor_if_condition.gd
│   │   │   │   │       ├── text_editor_images.gd
│   │   │   │   │       └── text_editor_special_tags.gd
│   │   │   │   └── variables
│   │   │   │       ├── variable_panel.tscn
│   │   │   │       ├── components
│   │   │   │       │   ├── variable_group.tscn
│   │   │   │       │   ├── variable_item.tscn
│   │   │   │       │   └── scripts
│   │   │   │       │       ├── variable_group.gd
│   │   │   │       │       └── variable_item.gd
│   │   │   │       └── scripts
│   │   │   │           ├── variable_editor.gd
│   │   │   │           └── variable_panel.gd
│   │   │   ├── scripts
│   │   │   │   ├── about_panel.gd
│   │   │   │   ├── editor.gd
│   │   │   │   ├── side_bar_controller.gd
│   │   │   │   ├── update_manager.gd
│   │   │   │   └── update_panel.gd
│   │   │   └── theme
│   │   │       ├── array_field_panel_highlight.tres
│   │   │       ├── dict_field_panel_highlight.tres
│   │   │       ├── empty_panel.tres
│   │   │       ├── error_alert.tres
│   │   │       ├── expander_subpanel_highlight.tres
│   │   │       ├── h_separator.tres
│   │   │       ├── input_text_error.tres
│   │   │       ├── node_panel.tres
│   │   │       ├── node_panel_selected.tres
│   │   │       ├── node_selected_titlebar.tres
│   │   │       ├── node_titlebar.tres
│   │   │       ├── panel_style.tres
│   │   │       ├── sprouty_dialogs_theme.tres
│   │   │       ├── styled_hover_button.tres
│   │   │       ├── styled_normal_button.tres
│   │   │       ├── tooltip_panel.tres
│   │   │       ├── v_separator.tres
│   │   │       ├── variable_group_panel.tres
│   │   │       ├── variable_group_subpanel.tres
│   │   │       └── warning_alert.tres
│   │   ├── event_nodes
│   │   │   ├── call_method_node.tscn
│   │   │   ├── comment_node.tscn
│   │   │   ├── condition_node.tscn
│   │   │   ├── dialogue_node.tscn
│   │   │   ├── jump_to_node.tscn
│   │   │   ├── options_node.tscn
│   │   │   ├── placeholder_node.tscn
│   │   │   ├── set_variable_node.tscn
│   │   │   ├── signal_node.tscn
│   │   │   ├── start_node.tscn
│   │   │   ├── wait_node.tscn
│   │   │   ├── custom_event_nodes
│   │   │   │   ├── custom_node.tscn
│   │   │   │   └── scripts
│   │   │   │       ├── custom_event_interpreter.gd
│   │   │   │       └── custom_node.gd
│   │   │   └── scripts
│   │   │       ├── base_node.gd
│   │   │       ├── call_method_node.gd
│   │   │       ├── comment_node.gd
│   │   │       ├── condition_node.gd
│   │   │       ├── dialogue_node.gd
│   │   │       ├── jump_to_node.gd
│   │   │       ├── options_node.gd
│   │   │       ├── placeholder_node.gd
│   │   │       ├── set_variable_node.gd
│   │   │       ├── signal_node.gd
│   │   │       ├── start_node.gd
│   │   │       └── wait_node.gd
│   │   ├── l10n
│   │   │   ├── l10n.csv
│   │   │   ├── l10n.en.translation
│   │   │   └── l10n.zh_Hans.translation
│   │   ├── nodes
│   │   │   ├── dialog_box.gd
│   │   │   ├── dialog_option.gd
│   │   │   ├── dialog_player.gd
│   │   │   ├── dialog_portrait.gd
│   │   │   └── defaults
│   │   │       ├── default_dialog_box.gd
│   │   │       ├── default_dialog_box.tscn
│   │   │       ├── default_portrait.gd
│   │   │       └── default_portrait.tscn
│   │   ├── resources
│   │   │   ├── character_data.gd
│   │   │   ├── dialogue_data.gd
│   │   │   └── portrait_data.gd
│   │   └── utils
│   │       ├── event_interpreter.gd
│   │       ├── resource_manager.gd
│   │       ├── settings_manager.gd
│   │       ├── translation_manager.gd
│   │       ├── variable_manager.gd
│   │       ├── variable_utils.gd
│   │       ├── files
│   │       │   ├── csv_file_manager.gd
│   │       │   └── file_utils.gd
│   │       ├── tags_parsing
│   │       │   ├── tags_parser.gd
│   │       │   └── tags
│   │       │       ├── if_tag_processor.gd
│   │       │       ├── repeat_tag_processor.gd
│   │       │       ├── speed_tag_processor.gd
│   │       │       ├── tag_processor.gd
│   │       │       └── wait_tag_processor.gd
│   │       └── test_scene
│   │           ├── dialog_test_scene.gd
│   │           └── dialog_test_scene.tscn
│   └── zylann.hterrain
│       ├── LICENSE.md
│       ├── hterrain.gd
│       ├── hterrain_chunk.gd
│       ├── hterrain_chunk_debug.gd
│       ├── hterrain_collider.gd
│       ├── hterrain_data.gd
│       ├── hterrain_detail_layer.gd
│       ├── hterrain_mesher.gd
│       ├── hterrain_resource_loader.gd
│       ├── hterrain_resource_saver.gd
│       ├── hterrain_texture_set.gd
│       ├── plugin.cfg
│       ├── doc
│       │   ├── .gdignore
│       │   ├── mkdocs.yml
│       │   ├── requirements.txt
│       │   └── docs
│       │       ├── index.md
│       │       └── images
│       │           ├── alpha_blending_and_depth_blending.png
│       │           ├── bad_array_blending.png
│       │           ├── brush_editor.png
│       │           ├── channel_packer.png
│       │           ├── choose_bullet_physics.png
│       │           ├── color_painting.png
│       │           ├── data_directory_property.png
│       │           ├── default_terrain.png
│       │           ├── detail_layers.png
│       │           ├── dilation.png
│       │           ├── erosion_slope.png
│       │           ├── erosion_steps.png
│       │           ├── generator.png
│       │           ├── gimp_png_preserve_colors.png
│       │           ├── grass_models.png
│       │           ├── hole_painting.png
│       │           ├── ignore_tools_on_export.png
│       │           ├── importer.png
│       │           ├── inspector_texture_set.png
│       │           ├── inspector_texture_set_save.png
│       │           ├── lod_geometry.png
│       │           ├── lookdev_grass.png
│       │           ├── lookdev_menu.png
│       │           ├── lots_of_textures_blending.png
│       │           ├── low_poly.png
│       │           ├── normalmap_conventions.png
│       │           ├── overview.png
│       │           ├── panel_import_button.png
│       │           ├── panel_textures_edit_button.png
│       │           ├── pbr_textures.png
│       │           ├── resize_tool.png
│       │           ├── sculpting_tools.png
│       │           ├── single_sampling_and_triplanar_sampling.png
│       │           ├── slope_limit_tool.png
│       │           ├── splatmap_and_textured_result.png
│       │           ├── texture_array_import_dock.png
│       │           ├── texture_atlas_example.png
│       │           ├── texture_dialog.png
│       │           ├── texture_set_editor.png
│       │           ├── texture_set_import_tool.png
│       │           ├── texture_set_import_tool_directory.png
│       │           ├── texture_set_import_tool_success.png
│       │           ├── texture_set_import_tool_texture_types.png
│       │           ├── texture_slots.png
│       │           ├── tiling_artifacts.png
│       │           ├── tiling_reduction.png
│       │           ├── transition_array_blending.png
│       │           ├── update_editor_collider.png
│       │           └── warped_checker_variations.png
│       ├── models
│       │   ├── grass_quad.obj
│       │   ├── grass_quad_x2.obj
│       │   ├── grass_quad_x3.obj
│       │   └── grass_quad_x4.obj
│       ├── native
│       │   ├── .clang-format
│       │   ├── .gitignore
│       │   ├── SConstruct
│       │   ├── factory.gd
│       │   ├── image_utils_generic.gd
│       │   ├── quad_tree_lod_generic.gd
│       │   └── src
│       │       ├── .gdignore
│       │       ├── gd_library.cpp
│       │       ├── image_utils.cpp
│       │       ├── image_utils.h
│       │       ├── int_range_2d.h
│       │       ├── math_funcs.h
│       │       ├── quad_tree_lod.cpp
│       │       ├── quad_tree_lod.h
│       │       └── vector2i.h
│       ├── shaders
│       │   ├── array.gdshader
│       │   ├── array_global.gdshader
│       │   ├── detail.gdshader
│       │   ├── lookdev.gdshader
│       │   ├── low_poly.gdshader
│       │   ├── multisplat16.gdshader
│       │   ├── multisplat16_global.gdshader
│       │   ├── multisplat16_lite.gdshader
│       │   ├── simple4.gdshader
│       │   ├── simple4_global.gdshader
│       │   ├── simple4_lite.gdshader
│       │   └── include
│       │       ├── heightmap.gdshaderinc
│       │       └── heightmap_rgb8_encoding.gdshaderinc
│       ├── tools
│       │   ├── bump2normal_tex.gdshader
│       │   ├── generate_mesh_dialog.gd
│       │   ├── generate_mesh_dialog.tscn
│       │   ├── globalmap_baker.gd
│       │   ├── load_texture_dialog.gd
│       │   ├── normalmap_baker.gd
│       │   ├── panel.gd
│       │   ├── panel.tscn
│       │   ├── plugin.gd
│       │   ├── preview_generator.gd
│       │   ├── progress_window.gd
│       │   ├── progress_window.tscn
│       │   ├── terrain_preview.gd
│       │   ├── terrain_preview.tscn
│       │   ├── about
│       │   │   ├── about_dialog.gd
│       │   │   └── about_dialog.tscn
│       │   ├── brush
│       │   │   ├── brush.gd
│       │   │   ├── brush_editor.gd
│       │   │   ├── brush_editor.tscn
│       │   │   ├── brush_editor_overlay.gd
│       │   │   ├── brush_editor_overlay.tscn
│       │   │   ├── decal.gd
│       │   │   ├── decal.gdshader
│       │   │   ├── no_blend.gdshader
│       │   │   ├── no_blend_rf.gdshader
│       │   │   ├── painter.gd
│       │   │   ├── terrain_painter.gd
│       │   │   ├── settings_dialog
│       │   │   │   ├── brush_settings_dialog.gd
│       │   │   │   ├── brush_settings_dialog.tscn
│       │   │   │   ├── preview_painter.gd
│       │   │   │   ├── preview_scratchpad.gd
│       │   │   │   └── preview_scratchpad.tscn
│       │   │   ├── shaders
│       │   │   │   ├── alpha.gdshader
│       │   │   │   ├── color.gdshader
│       │   │   │   ├── erode.gdshader
│       │   │   │   ├── flatten.gdshader
│       │   │   │   ├── level.gdshader
│       │   │   │   ├── raise.gdshader
│       │   │   │   ├── smooth.gdshader
│       │   │   │   ├── splat16.gdshader
│       │   │   │   ├── splat4.gdshader
│       │   │   │   └── splat_indexed.gdshader
│       │   │   └── shapes
│       │   │       ├── acrylic1.exr
│       │   │       ├── round0.exr
│       │   │       ├── round1.exr
│       │   │       ├── round1.exr.import~RF6ede5bc.TMP
│       │   │       ├── round2.exr
│       │   │       ├── round2.exr.import~RF6f45bf9.TMP
│       │   │       ├── round3.exr
│       │   │       ├── round3.exr.import~RF6ede5db.TMP
│       │   │       ├── smoke.exr
│       │   │       ├── texture1.exr
│       │   │       ├── thing.exr
│       │   │       └── vegetation1.exr
│       │   ├── detail_editor
│       │   │   ├── detail_editor.gd
│       │   │   └── detail_editor.tscn
│       │   ├── exporter
│       │   │   ├── export_image_dialog.gd
│       │   │   └── export_image_dialog.tscn
│       │   ├── generator
│       │   │   ├── generator_dialog.gd
│       │   │   ├── generator_dialog.tscn
│       │   │   ├── texture_generator.gd
│       │   │   ├── texture_generator_pass.gd
│       │   │   └── shaders
│       │   │       ├── bump2normal.gdshader
│       │   │       ├── erode.gdshader
│       │   │       └── perlin_noise.gdshader
│       │   ├── icons
│       │   │   ├── brush_circle.svg
│       │   │   ├── brush_circle_background.svg
│       │   │   ├── empty.png
│       │   │   ├── icon_anchor_bottom.svg
│       │   │   ├── icon_anchor_bottom_left.svg
│       │   │   ├── icon_anchor_bottom_right.svg
│       │   │   ├── icon_anchor_center.svg
│       │   │   ├── icon_anchor_left.svg
│       │   │   ├── icon_anchor_right.svg
│       │   │   ├── icon_anchor_top.svg
│       │   │   ├── icon_anchor_top_left.svg
│       │   │   ├── icon_anchor_top_right.svg
│       │   │   ├── icon_detail_layer_node.svg
│       │   │   ├── icon_grass.svg
│       │   │   ├── icon_heightmap_color.svg
│       │   │   ├── icon_heightmap_data.svg
│       │   │   ├── icon_heightmap_erode.svg
│       │   │   ├── icon_heightmap_flatten.svg
│       │   │   ├── icon_heightmap_level.svg
│       │   │   ├── icon_heightmap_lower.svg
│       │   │   ├── icon_heightmap_mask.svg
│       │   │   ├── icon_heightmap_node.svg
│       │   │   ├── icon_heightmap_node_large.svg
│       │   │   ├── icon_heightmap_paint.svg
│       │   │   ├── icon_heightmap_raise.svg
│       │   │   ├── icon_heightmap_smooth.svg
│       │   │   ├── icon_heightmap_unmask.svg
│       │   │   ├── icon_long_arrow_down.svg
│       │   │   ├── icon_long_arrow_right.svg
│       │   │   ├── icon_minimap_out_of_range_position.svg
│       │   │   ├── icon_minimap_position.svg
│       │   │   ├── icon_small_circle.svg
│       │   │   └── white.png
│       │   ├── importer
│       │   │   ├── importer_dialog.gd
│       │   │   └── importer_dialog.tscn
│       │   ├── inspector
│       │   │   ├── inspector.gd
│       │   │   └── inspector.tscn
│       │   ├── minimap
│       │   │   ├── minimap.gd
│       │   │   ├── minimap.tscn
│       │   │   ├── minimap_normal.gdshader
│       │   │   ├── minimap_overlay.gd
│       │   │   └── ratio_container.gd
│       │   ├── packed_textures
│       │   │   └── packed_texture_util.gd
│       │   ├── resize_dialog
│       │   │   ├── resize_dialog.gd
│       │   │   └── resize_dialog.tscn
│       │   ├── texture_editor
│       │   │   ├── display_alpha.gdshader
│       │   │   ├── display_alpha_material.tres
│       │   │   ├── display_alpha_slice.gdshader
│       │   │   ├── display_color.gdshader
│       │   │   ├── display_color_material.tres
│       │   │   ├── display_color_slice.gdshader
│       │   │   ├── display_normal.gdshader
│       │   │   ├── flow_container.gd
│       │   │   ├── texture_editor.gd
│       │   │   ├── texture_editor.tscn
│       │   │   ├── texture_list.gd
│       │   │   ├── texture_list.tscn
│       │   │   ├── texture_list_item.gd
│       │   │   ├── texture_list_item.tscn
│       │   │   └── set_editor
│       │   │       ├── source_file_item_editor.gd
│       │   │       ├── source_file_item_editor.tscn
│       │   │       ├── texture_set_editor.gd
│       │   │       ├── texture_set_editor.tscn
│       │   │       ├── texture_set_import_editor.gd
│       │   │       └── texture_set_import_editor.tscn
│       │   └── util
│       │       ├── dialog_fitter.gd
│       │       ├── dialog_fitter.tscn
│       │       ├── editor_util.gd
│       │       ├── interval_slider.gd
│       │       ├── resource_importer_texture.gd
│       │       ├── resource_importer_texture_layered.gd
│       │       ├── result.gd
│       │       ├── rich_text_label_hyperlinks.gd
│       │       ├── spin_slider.gd
│       │       └── spin_slider.tscn
│       └── util
│           ├── direct_mesh_instance.gd
│           ├── direct_multimesh_instance.gd
│           ├── errors.gd
│           ├── grid.gd
│           ├── image_file_cache.gd
│           ├── logger.gd
│           ├── util.gd
│           └── xyz_format.gd
├── assets
│   ├── art_direction
│   │   ├── ART_BIBLE.md
│   │   ├── generated_item_icons_sheet.jpg
│   │   ├── generated_location_cards_extra_sheet.jpg
│   │   ├── generated_location_cards_sheet.jpg
│   │   ├── generated_map_markers_sheet.jpg
│   │   ├── generated_ui_foundation_icons_sheet.jpg
│   │   └── visual_reference_sheet.png
│   ├── audio
│   │   ├── SOUND_DESIGN.md
│   │   ├── industry_divest.wav
│   │   ├── industry_invest.wav
│   │   ├── ledger_update.wav
│   │   ├── map_arrive.wav
│   │   ├── map_move_step.wav
│   │   ├── map_target_set.wav
│   │   ├── market_slider_tick.wav
│   │   ├── sfxr_presets.json
│   │   ├── tavern_ambient_loop.wav
│   │   ├── tavern_move_step.wav
│   │   ├── tavern_step_exit.wav
│   │   ├── ui_back.wav
│   │   ├── ui_click_soft.wav
│   │   ├── ui_confirm_trade.mp3
│   │   ├── ui_error.wav
│   │   └── ui_open_panel.wav
│   ├── cards
│   │   ├── auction.png
│   │   ├── home.png
│   │   ├── industry_park.png
│   │   ├── leave.png
│   │   ├── magistrate_office.png
│   │   ├── market.png
│   │   ├── pet_capture.png
│   │   ├── residence.png
│   │   ├── talent_market.png
│   │   ├── tavern.png
│   │   ├── village_head_home.png
│   │   └── village_production.png
│   ├── codex
│   │   ├── pets
│   │   │   ├── crane_chick.png
│   │   │   ├── crane_chick_painted.png
│   │   │   ├── green_fox.png
│   │   │   ├── green_fox_painted.png
│   │   │   ├── yellow_dog.png
│   │   │   └── yellow_dog_painted.png
│   │   └── spells
│   │       ├── body_forging.png
│   │       ├── body_forging_painted.png
│   │       ├── fire_talisman.png
│   │       ├── fire_talisman_painted.png
│   │       ├── minor_heal.png
│   │       └── minor_heal_painted.png
│   ├── codex_pixel
│   │   ├── pixel-codex-pack.json
│   │   ├── pixel_codex_icon_pack.png
│   │   └── extracted
│   │       ├── body-forging
│   │       │   └── prop.png
│   │       ├── crane-chick
│   │       │   └── prop.png
│   │       ├── fire-talisman
│   │       │   └── prop.png
│   │       ├── green-fox
│   │       │   └── prop.png
│   │       ├── minor-heal
│   │       │   └── prop.png
│   │       └── yellow-dog
│   │           └── prop.png
│   ├── items
│   │   ├── ancient_scroll.png
│   │   ├── ceramic.png
│   │   ├── charcoal.png
│   │   ├── escort_contract.png
│   │   ├── farm_tools.png
│   │   ├── grain.png
│   │   ├── hemp.png
│   │   ├── herb.png
│   │   ├── horse.png
│   │   ├── iron_ore.png
│   │   ├── iron_sword.png
│   │   ├── leather.png
│   │   ├── leather_armor.png
│   │   ├── linen.png
│   │   ├── paper.png
│   │   ├── raw_silk.png
│   │   ├── rice.png
│   │   ├── river_freight_token.png
│   │   ├── salt.png
│   │   ├── short_bow.png
│   │   ├── silk_cloth.png
│   │   ├── spirit_jade.png
│   │   ├── tea.png
│   │   ├── timber.png
│   │   ├── war_horse.png
│   │   ├── wheat.png
│   │   ├── wine.png
│   │   └── wound_medicine.png
│   ├── locations
│   │   ├── estate_icon.png
│   │   ├── mystery_icon.png
│   │   ├── sect_icon.png
│   │   ├── town_icon.png
│   │   └── village_icon.png
│   ├── maps
│   │   ├── world_map.jpg
│   │   ├── world_map_placeholder.png
│   │   └── world_map_three_kingdoms.png
│   ├── models
│   │   ├── README.md
│   │   ├── npcs
│   │   │   ├── npc_female_placeholder.gltf
│   │   │   ├── npc_male_placeholder.gltf
│   │   │   └── npc_taoist_placeholder.gltf
│   │   └── player
│   │       └── player_placeholder.gltf
│   ├── models2d
│   │   └── characters
│   │       ├── pixel-character-pack.json
│   │       ├── pixel_character_model_pack.png
│   │       └── extracted
│   │           ├── clerk-zheng
│   │           │   └── prop.png
│   │           ├── doctor-hua
│   │           │   └── prop.png
│   │           ├── generic-female
│   │           │   └── prop.png
│   │           ├── generic-male
│   │           │   └── prop.png
│   │           ├── merchant-lu
│   │           │   └── prop.png
│   │           ├── player-xu-xuan
│   │           │   └── prop.png
│   │           ├── steward-xu
│   │           │   └── prop.png
│   │           ├── taoist-qingpao
│   │           │   └── prop.png
│   │           └── tavern-boss-du
│   │               └── prop.png
│   ├── png
│   │   ├── human1.png
│   │   ├── rice.png
│   │   └── village1.png
│   ├── props
│   │   └── tavern
│   │       ├── prop-pack.json
│   │       ├── tavern_props_pack.png
│   │       └── extracted
│   │           ├── bench
│   │           │   └── prop.png
│   │           ├── folded-screen
│   │           │   └── prop.png
│   │           ├── food-tray
│   │           │   └── prop.png
│   │           ├── low-stool
│   │           │   └── prop.png
│   │           ├── notice-board
│   │           │   └── prop.png
│   │           ├── oil-lamp
│   │           │   └── prop.png
│   │           ├── storage-chest
│   │           │   └── prop.png
│   │           ├── wine-jar
│   │           │   └── prop.png
│   │           └── wooden-table
│   │               └── prop.png
│   ├── scenes
│   │   ├── estate_background.png
│   │   ├── misty_valley_background.png
│   │   ├── mystery_background.png
│   │   ├── qingyun_gate_background.png
│   │   ├── sect_background.png
│   │   ├── tavern_pingyuan_base.png
│   │   ├── town_background.png
│   │   ├── town_heyang_background.png
│   │   ├── town_pingyuan_background.png
│   │   ├── village_background.png
│   │   └── village_qingxi_background.png
│   ├── ui
│   │   ├── model_xu_xuan_v2.jpg
│   │   ├── panel.png
│   │   ├── portrait_xu_xuan_v2.jpg
│   │   └── icons
│   │       ├── awakening.png
│   │       ├── backpack.png
│   │       ├── character.png
│   │       ├── family.png
│   │       ├── grain.png
│   │       ├── intel.png
│   │       ├── kingdom.png
│   │       ├── kingdom_coin.png
│   │       ├── party.png
│   │       ├── personal_coin.png
│   │       ├── pet.png
│   │       ├── player.png
│   │       ├── quest.png
│   │       ├── reputation.png
│   │       ├── system.png
│   │       └── warehouse.png
│   └── _deprecated
│       ├── characters_models
│       │   ├── adult_female_1.jpg
│       │   ├── adult_female_2.jpg
│       │   ├── adult_male_1.jpg
│       │   ├── adult_male_2.jpg
│       │   ├── elder_female_1.jpg
│       │   ├── elder_female_2.jpg
│       │   ├── elder_male_1.jpg
│       │   ├── elder_male_2.jpg
│       │   ├── youth_female_1.jpg
│       │   ├── youth_female_2.jpg
│       │   ├── youth_male_1.jpg
│       │   └── youth_male_2.jpg
│       ├── characters_portraits
│       │   ├── adult_female_01.jpg
│       │   ├── adult_female_02.jpg
│       │   ├── adult_female_1.jpg
│       │   ├── adult_female_2.jpg
│       │   ├── adult_male_01.jpg
│       │   ├── adult_male_02.jpg
│       │   ├── adult_male_1.jpg
│       │   ├── adult_male_2.jpg
│       │   ├── elder_female_01.jpg
│       │   ├── elder_female_02.jpg
│       │   ├── elder_female_1.jpg
│       │   ├── elder_female_2.jpg
│       │   ├── elder_male_01.jpg
│       │   ├── elder_male_02.jpg
│       │   ├── elder_male_1.jpg
│       │   ├── elder_male_2.jpg
│       │   ├── youth_female_01.jpg
│       │   ├── youth_female_02.jpg
│       │   ├── youth_female_1.jpg
│       │   ├── youth_female_2.jpg
│       │   ├── youth_male_01.jpg
│       │   ├── youth_male_02.jpg
│       │   ├── youth_male_1.jpg
│       │   └── youth_male_2.jpg
│       ├── duplicate_models
│       │   ├── adult_female_01.jpg
│       │   ├── adult_female_02.jpg
│       │   ├── adult_male_01.jpg
│       │   ├── adult_male_02.jpg
│       │   ├── elder_female_01.jpg
│       │   ├── elder_female_02.jpg
│       │   ├── elder_male_01.jpg
│       │   ├── elder_male_02.jpg
│       │   ├── youth_female_01.jpg
│       │   ├── youth_female_02.jpg
│       │   ├── youth_male_01.jpg
│       │   └── youth_male_02.jpg
│       ├── mounts
│       │   ├── horse_gallop.jpg
│       │   ├── horse_gallop.png
│       │   ├── horse_idle.jpg
│       │   ├── horse_idle.png
│       │   ├── horse_interact.jpg
│       │   ├── horse_interact.png
│       │   ├── horse_rear.jpg
│       │   ├── horse_rear.png
│       │   ├── horse_walk.jpg
│       │   ├── horse_walk.png
│       │   ├── qilin_gallop.jpg
│       │   ├── qilin_gallop.png
│       │   ├── qilin_idle.jpg
│       │   ├── qilin_idle.png
│       │   ├── qilin_interact.jpg
│       │   ├── qilin_interact.png
│       │   ├── qilin_rear.jpg
│       │   ├── qilin_rear.png
│       │   ├── qilin_walk.jpg
│       │   └── qilin_walk.png
│       ├── npc_portraits
│       │   ├── npc_bandit_scout_zhu_001.png
│       │   ├── npc_boatman_wang_001.png
│       │   ├── npc_chen_child_001.png
│       │   ├── npc_chen_head_001.png
│       │   ├── npc_chen_madam_001.png
│       │   ├── npc_clerk_zheng_001.png
│       │   ├── npc_doctor_hua_001.png
│       │   ├── npc_escort_broker_ma_001.png
│       │   ├── npc_heyang_child_001.png
│       │   ├── npc_heyang_lord_001.png
│       │   ├── npc_heyang_madam_001.png
│       │   ├── npc_historical_caocao_001.png
│       │   ├── npc_historical_liubei_001.png
│       │   ├── npc_historical_xunyu_001.png
│       │   ├── npc_historical_zhugeliang_001.png
│       │   ├── npc_lin_child_001.png
│       │   ├── npc_lin_head_001.png
│       │   ├── npc_lin_madam_001.png
│       │   ├── npc_merchant_lu_001.png
│       │   ├── npc_mysterious_taoist_001.png
│       │   ├── npc_pingyuan_child_001.png
│       │   ├── npc_pingyuan_lord_001.png
│       │   ├── npc_pingyuan_madam_001.png
│       │   ├── npc_player_child_001.png
│       │   ├── npc_player_spouse_001.png
│       │   ├── npc_qingyun_attendant_001.png
│       │   ├── npc_smith_ge_001.png
│       │   ├── npc_steward_xu_001.png
│       │   ├── npc_tavern_boss_pingyuan_001.png
│       │   ├── npc_villager_lin_001.png
│       │   ├── npc_wanderer_yue_001.png
│       │   ├── npc_wang_child_001.png
│       │   ├── npc_wang_head_001.png
│       │   ├── npc_wang_madam_001.png
│       │   ├── npc_weaver_su_001.png
│       │   ├── player_001.png
│       │   └── rival_chen.png
│       ├── npc_sprites
│       │   └── tavern_boss_idle.png
│       ├── player_sprites
│       │   └── player_walk_4dir.png
│       └── sprites
│           ├── adult_female_1_attack.jpg
│           ├── adult_female_1_attack.png
│           ├── adult_female_1_idle.jpg
│           ├── adult_female_1_idle.png
│           ├── adult_female_1_interact.jpg
│           ├── adult_female_1_interact.png
│           ├── adult_female_1_ride.jpg
│           ├── adult_female_1_ride.png
│           ├── adult_female_1_walk.jpg
│           ├── adult_female_1_walk.png
│           ├── adult_female_2_attack.jpg
│           ├── adult_female_2_attack.png
│           ├── adult_female_2_idle.jpg
│           ├── adult_female_2_idle.png
│           ├── adult_female_2_interact.jpg
│           ├── adult_female_2_interact.png
│           ├── adult_female_2_ride.jpg
│           ├── adult_female_2_ride.png
│           ├── adult_female_2_walk.jpg
│           ├── adult_female_2_walk.png
│           ├── adult_male_1_attack.jpg
│           ├── adult_male_1_attack.png
│           ├── adult_male_1_idle.jpg
│           ├── adult_male_1_idle.png
│           ├── adult_male_1_interact.jpg
│           ├── adult_male_1_interact.png
│           ├── adult_male_1_ride.jpg
│           ├── adult_male_1_ride.png
│           ├── adult_male_1_walk.jpg
│           ├── adult_male_1_walk.png
│           ├── adult_male_2_attack.jpg
│           ├── adult_male_2_attack.png
│           ├── adult_male_2_idle.jpg
│           ├── adult_male_2_idle.png
│           ├── adult_male_2_interact.jpg
│           ├── adult_male_2_interact.png
│           ├── adult_male_2_ride.jpg
│           ├── adult_male_2_ride.png
│           ├── adult_male_2_walk.jpg
│           ├── adult_male_2_walk.png
│           ├── elder_female_1_attack.jpg
│           ├── elder_female_1_attack.png
│           ├── elder_female_1_idle.jpg
│           ├── elder_female_1_idle.png
│           ├── elder_female_1_interact.jpg
│           ├── elder_female_1_interact.png
│           ├── elder_female_1_ride.jpg
│           ├── elder_female_1_ride.png
│           ├── elder_female_1_walk.jpg
│           ├── elder_female_1_walk.png
│           ├── elder_female_2_attack.jpg
│           ├── elder_female_2_attack.png
│           ├── elder_female_2_idle.jpg
│           ├── elder_female_2_idle.png
│           ├── elder_female_2_interact.jpg
│           ├── elder_female_2_interact.png
│           ├── elder_female_2_ride.jpg
│           ├── elder_female_2_ride.png
│           ├── elder_female_2_walk.jpg
│           ├── elder_female_2_walk.png
│           ├── elder_male_1_attack.jpg
│           ├── elder_male_1_attack.png
│           ├── elder_male_1_idle.jpg
│           ├── elder_male_1_idle.png
│           ├── elder_male_1_interact.jpg
│           ├── elder_male_1_interact.png
│           ├── elder_male_1_ride.jpg
│           ├── elder_male_1_ride.png
│           ├── elder_male_1_walk.jpg
│           ├── elder_male_1_walk.png
│           ├── elder_male_2_attack.jpg
│           ├── elder_male_2_attack.png
│           ├── elder_male_2_idle.jpg
│           ├── elder_male_2_idle.png
│           ├── elder_male_2_interact.jpg
│           ├── elder_male_2_interact.png
│           ├── elder_male_2_ride.jpg
│           ├── elder_male_2_ride.png
│           ├── elder_male_2_walk.jpg
│           ├── elder_male_2_walk.png
│           ├── youth_female_1_attack.jpg
│           ├── youth_female_1_attack.png
│           ├── youth_female_1_idle.jpg
│           ├── youth_female_1_idle.png
│           ├── youth_female_1_interact.jpg
│           ├── youth_female_1_interact.png
│           ├── youth_female_1_ride.jpg
│           ├── youth_female_1_ride.png
│           ├── youth_female_1_walk.jpg
│           ├── youth_female_1_walk.png
│           ├── youth_female_2_attack.jpg
│           ├── youth_female_2_attack.png
│           ├── youth_female_2_idle.jpg
│           ├── youth_female_2_idle.png
│           ├── youth_female_2_interact.jpg
│           ├── youth_female_2_interact.png
│           ├── youth_female_2_ride.jpg
│           ├── youth_female_2_ride.png
│           ├── youth_female_2_walk.jpg
│           ├── youth_female_2_walk.png
│           ├── youth_male_1_attack.jpg
│           ├── youth_male_1_attack.png
│           ├── youth_male_1_idle.jpg
│           ├── youth_male_1_idle.png
│           ├── youth_male_1_interact.jpg
│           ├── youth_male_1_interact.png
│           ├── youth_male_1_ride.jpg
│           ├── youth_male_1_ride.png
│           ├── youth_male_1_walk.jpg
│           ├── youth_male_1_walk.png
│           ├── youth_male_2_attack.jpg
│           ├── youth_male_2_attack.png
│           ├── youth_male_2_idle.jpg
│           ├── youth_male_2_idle.png
│           ├── youth_male_2_interact.jpg
│           ├── youth_male_2_interact.png
│           ├── youth_male_2_ride.jpg
│           ├── youth_male_2_ride.png
│           ├── youth_male_2_walk.jpg
│           └── youth_male_2_walk.png
├── data
│   ├── ai_prompts
│   │   ├── dialogue
│   │   │   └── npc_dialogue_default.md
│   │   └── events
│   │       ├── diplomacy.md
│   │       ├── industry_blueprint.md
│   │       ├── internal_affairs.md
│   │       └── raw_material_exploration.md
│   ├── appearance
│   │   ├── paperdoll_config.json
│   │   ├── portrait_model_map.json
│   │   └── sprite_sheet_config.json
│   ├── art
│   │   ├── art_asset_manifest.json
│   │   ├── art_prompts.json
│   │   └── generated_asset_sources.json
│   ├── characters
│   │   └── character_presets.json
│   ├── codex
│   │   └── codex_base.json
│   ├── families
│   │   └── families_base.json
│   ├── industries
│   │   └── industry_templates.json
│   ├── items
│   │   └── items_base.json
│   ├── kingdoms
│   │   └── kingdoms_base.json
│   ├── locations
│   │   └── locations_base.json
│   ├── npcs
│   │   └── npcs_base.json
│   ├── pets
│   │   └── pet_capture_config.json
│   ├── soldiers
│   │   └── soldier_types.json
│   └── ui
│       └── status_bar.json
├── debug
│   └── ui_screens
│       ├── 01_map.png
│       ├── 02_town.png
│       ├── 03_player_role.png
│       ├── 04_family.png
│       ├── 05_kingdom.png
│       ├── 06_intel.png
│       ├── 07_market.png
│       ├── 08_tavern.png
│       ├── 09_npc_card.png
│       ├── 10_paperdoll_basic.png
│       ├── 11_paperdoll_face.png
│       ├── 12_paperdoll_body.png
│       ├── 13_paperdoll_equip.png
│       ├── 14_paperdoll_female.png
│       ├── contact_sheet.png
│       └── map_locations_preview.png
├── scenes
│   ├── battle
│   │   └── war_battle_screen.tscn
│   ├── location
│   │   └── location_scene.tscn
│   ├── main
│   │   └── main.tscn
│   ├── tavern
│   │   └── tavern_scene.tscn
│   ├── tools
│   │   ├── capture_ui_screens.tscn
│   │   ├── capture_verify_interfaces.tscn
│   │   └── page_screenshot_tool.tscn
│   ├── ui
│   │   ├── components
│   │   │   ├── empty_state.tscn
│   │   │   ├── entity_card.tscn
│   │   │   ├── expandable_entry.tscn
│   │   │   ├── item_row.tscn
│   │   │   ├── page_shell.tscn
│   │   │   ├── resource_entry.tscn
│   │   │   ├── stat_row.tscn
│   │   │   └── team_list_item.tscn
│   │   ├── pages
│   │   │   ├── auction_page.tscn
│   │   │   ├── caravan_page.tscn
│   │   │   ├── character_page.tscn
│   │   │   ├── chronicle_page.tscn
│   │   │   ├── codex_page.tscn
│   │   │   ├── family_page.tscn
│   │   │   ├── industry_page.tscn
│   │   │   ├── intel_page.tscn
│   │   │   ├── intelligence_page.tscn
│   │   │   ├── inventory_page.tscn
│   │   │   ├── kingdom_page.tscn
│   │   │   ├── market_page.tscn
│   │   │   ├── pet_page.tscn
│   │   │   ├── save_load_page.tscn
│   │   │   ├── settings_page.tscn
│   │   │   ├── system_page.tscn
│   │   │   ├── task_page.tscn
│   │   │   └── team_page.tscn
│   │   ├── persistent
│   │   │   ├── bottom_navigation.tscn
│   │   │   ├── context_panel.tscn
│   │   │   ├── notification_host.tscn
│   │   │   └── top_hud.tscn
│   │   ├── popups
│   │   │   ├── base_popup.tscn
│   │   │   ├── confirm_dialog.tscn
│   │   │   ├── error_dialog.tscn
│   │   │   ├── item_detail_dialog.tscn
│   │   │   ├── npc_detail_dialog.tscn
│   │   │   ├── quantity_dialog.tscn
│   │   │   └── reward_dialog.tscn
│   │   └── shell
│   │       └── game_shell.tscn
│   └── world_map
│       └── world_map.tscn
├── scripts
│   ├── utils.gd
│   ├── autoloads
│   │   ├── audio_manager.gd
│   │   ├── data_manager.gd
│   │   ├── event_bus.gd
│   │   ├── game.gd
│   │   ├── save_manager.gd
│   │   └── world.gd
│   ├── character
│   │   └── character_sprite_manager.gd
│   ├── companions
│   │   └── pet_capture_system.gd
│   ├── core
│   │   ├── game_event_hub.gd
│   │   └── world_state.gd
│   ├── economy
│   │   ├── caravan_logistics_system.gd
│   │   ├── economy_system.gd
│   │   ├── market_pricing.gd
│   │   ├── tax_and_settlement.gd
│   │   ├── trading_system.gd
│   │   └── village_production_system.gd
│   ├── npc
│   │   ├── npc_dialogue_system.gd
│   │   └── npc_schedule_system.gd
│   ├── tools
│   │   ├── art_asset_audit.gd
│   │   ├── capture_ui_screens.gd
│   │   ├── capture_ui_screens_node.gd
│   │   ├── capture_verify_interfaces.gd
│   │   ├── check_runtime_texture.gd
│   │   ├── check_save_path.gd
│   │   ├── page_screenshot_tool.gd
│   │   ├── register_ui_foundation_art.gd
│   │   ├── verify_components.gd
│   │   ├── verify_full_load.gd
│   │   ├── verify_page_runtime.gd
│   │   └── verify_system_page.gd
│   ├── ui
│   │   ├── character_marker.gd
│   │   ├── main_screen.gd
│   │   ├── tavern_scene.gd
│   │   ├── art
│   │   │   ├── art_asset_resolver.gd
│   │   │   └── ui_icon_registry.gd
│   │   ├── components
│   │   │   ├── character_display.gd
│   │   │   ├── empty_state.gd
│   │   │   ├── entity_card.gd
│   │   │   ├── expandable_entry.gd
│   │   │   ├── item_row.gd
│   │   │   ├── ledger_shell.gd
│   │   │   ├── radar_chart.gd
│   │   │   ├── resource_entry.gd
│   │   │   ├── scene_entry_card.gd
│   │   │   ├── scene_movement_controller.gd
│   │   │   ├── stat_row.gd
│   │   │   ├── team_list_item.gd
│   │   │   └── ui_kit.gd
│   │   ├── controllers
│   │   │   ├── caravan_controller.gd
│   │   │   ├── debug_controller.gd
│   │   │   ├── family_business_controller.gd
│   │   │   ├── family_controller.gd
│   │   │   ├── family_tabs_controller.gd
│   │   │   ├── home_controller.gd
│   │   │   ├── intel_codex_controller.gd
│   │   │   ├── intel_controller.gd
│   │   │   ├── intel_data_controller.gd
│   │   │   ├── intel_save_controller.gd
│   │   │   ├── kingdom_business_controller.gd
│   │   │   ├── kingdom_controller.gd
│   │   │   ├── kingdom_tabs_controller.gd
│   │   │   ├── location_scene_controller.gd
│   │   │   ├── location_services_controller.gd
│   │   │   ├── main_hud_controller.gd
│   │   │   ├── main_map_controller.gd
│   │   │   ├── main_menu_controller.gd
│   │   │   ├── main_modal_controller.gd
│   │   │   ├── main_ui_build_controller.gd
│   │   │   ├── market_controller.gd
│   │   │   ├── npc_dialogue_controller.gd
│   │   │   ├── npc_duel_controller.gd
│   │   │   ├── npc_gift_controller.gd
│   │   │   ├── npc_interaction_controller.gd
│   │   │   ├── shared_deps.gd
│   │   │   ├── tavern_controller.gd
│   │   │   ├── war_battle_controller.gd
│   │   │   ├── war_battle_input_controller.gd
│   │   │   ├── war_battle_logic_controller.gd
│   │   │   └── war_battle_ui_controller.gd
│   │   ├── helpers
│   │   │   ├── format_utils.gd
│   │   │   └── ui_helpers.gd
│   │   ├── navigation
│   │   │   ├── ui_cache_policy.gd
│   │   │   ├── ui_page.gd
│   │   │   ├── ui_page_registry.gd
│   │   │   └── ui_router.gd
│   │   ├── pages
│   │   │   ├── auction_page.gd
│   │   │   ├── caravan_page.gd
│   │   │   ├── character_page.gd
│   │   │   ├── chronicle_page.gd
│   │   │   ├── codex_page.gd
│   │   │   ├── family_page.gd
│   │   │   ├── feature_page.gd
│   │   │   ├── industry_page.gd
│   │   │   ├── intel_page.gd
│   │   │   ├── inventory_page.gd
│   │   │   ├── kingdom_page.gd
│   │   │   ├── market_page.gd
│   │   │   ├── pet_page.gd
│   │   │   ├── save_load_page.gd
│   │   │   ├── settings_page.gd
│   │   │   ├── system_page.gd
│   │   │   ├── task_page.gd
│   │   │   └── team_page.gd
│   │   ├── persistent
│   │   │   ├── bottom_navigation.gd
│   │   │   └── notification_host.gd
│   │   ├── popups
│   │   │   ├── base_popup.gd
│   │   │   └── popup_host.gd
│   │   ├── shell
│   │   │   └── game_shell.gd
│   │   └── theme
│   │       ├── ui_theme_factory.gd
│   │       └── ui_tokens.gd
│   └── world
│       ├── ai_config_system.gd
│       ├── appearance_system.gd
│       ├── auction_system.gd
│       ├── caravan_system.gd
│       ├── diplomacy_system.gd
│       ├── economy_bridge.gd
│       ├── industry_system.gd
│       ├── life_cycle_system.gd
│       ├── pet_system.gd
│       ├── sanguo_event_system.gd
│       └── soldier_system.gd
└── tests
    ├── test_case.gd
    └── ui
        ├── test_all_feature_scenes.gd
        ├── test_game_shell.gd
        ├── test_main_screen_layout.gd
        ├── test_tavern_presentation.gd
        ├── test_ui_components.gd
        ├── test_ui_helpers.gd
        ├── test_ui_page_lifecycle.gd
        ├── test_ui_router.gd
        └── test_ui_theme_factory.gd
```

---

## 三、项目自有代码详解

### Autoloads（6个）

#### `scripts/autoloads/audio_manager.gd`
- **class_name**: 无 | **extends**: Node | **行数**: 171
- **功能概述**: 音频管理 autoload 单例。负责管理 UI 音效、环境音和循环音的播放，使用对象池模式复用 SFX 播放器。支持按名称映射到音频资源路径，自动检测音频格式并设置循环模式，还提供总线音量控制功能。
- **引用了哪些代码**: 资源路径常量 `res://assets/audio/`；运行时 `load(path)` 加载音频流；调用 Godot 内置 `AudioServer`/`ResourceLoader`
- **被哪些代码引用**: `main_screen.gd`（`AudioManager.play()`）、`tavern_controller.gd`（`play_ambient()`/`stop_ambient()`）、`main_map_controller.gd`（`play()`/`play_loop()`/`stop_loop()`）、`tavern_scene.gd`、`chronicle_page.gd`、`pet_page.gd`、`kingdom_page.gd`、`family_page.gd`、`character_page.gd`、`intel_data_controller.gd`

#### `scripts/autoloads/data_manager.gd`
- **class_name**: 无 | **extends**: Node | **行数**: 60
- **功能概述**: 数据管理 autoload 单例。负责从 JSON 文件加载所有基础游戏数据（地点、NPC、家族、王国、物品、宠物、士兵、外观、图鉴、产业、UI 状态栏等14类），提供统一的数据访问接口。
- **引用了哪些代码**: 14个 JSON 数据文件路径（`res://data/` 下）；Godot 内置 `FileAccess`/`JSON`
- **被哪些代码引用**: `world.gd`（`DataManager.load_all()`/`DataManager.reload()`）

#### `scripts/autoloads/event_bus.gd`
- **class_name**: 无 | **extends**: Node | **行数**: 17
- **功能概述**: 全局信号总线 autoload 单例。定义了游戏中所有核心事件信号（游戏开始、世界状态变化、时间推进、地点进入、旅行、资源变化、NPC 关系变化、编年记录、存读档完成、通知请求等），作为解耦各系统的通信枢纽。
- **引用了哪些代码**: 无外部引用
- **被哪些代码引用**: `world.gd`（大量信号 emit）、`save_manager.gd`（`notice_requested`/`save_completed`/`load_completed`）、`main_screen.gd`（信号 connect）、`family_page.gd`/`family_business_controller.gd`/`caravan_controller.gd`（`world_state_changed.emit()`）

#### `scripts/autoloads/game.gd`
- **class_name**: 无 | **extends**: Node | **行数**: 27
- **功能概述**: 游戏流程控制 autoload 单例。提供新游戏开始、当前游戏保存、加载存档、检测存档是否存在、退出游戏等高层接口，是对 World 和 SaveManager 的简单封装。
- **引用了哪些代码**: `World.create_new_world()`、`SaveManager.save_game()`、`SaveManager.load_game()`、`World.set_state()`、`SaveManager.has_save()`
- **被哪些代码引用**: `save_load_page.gd`（`Game.save_current_game()`/`Game.load_saved_game()`）、`system_page.gd`（`Game.save_current_game()`/`Game.load_saved_game()`/`Game.quit_game()`）、`intel_save_controller.gd`

#### `scripts/autoloads/save_manager.gd`
- **class_name**: 无 | **extends**: Node | **行数**: 120
- **功能概述**: 存档管理 autoload 单例。负责将 WorldState 序列化为 JSON 保存到 `user://saves` 目录，以及从 JSON 反序列化恢复。支持存档版本迁移、存档列表展示（含年份/日期/玩家名）、删除存档、slot ID 安全过滤等功能。
- **引用了哪些代码**: `load("res://scripts/core/world_state.gd")` 动态加载 WorldState；`EventBus.notice_requested`/`save_completed`/`load_completed`；Godot 内置 `FileAccess`/`JSON`/`DirAccess`
- **被哪些代码引用**: `game.gd`（`save_game()`/`load_game()`/`has_save()`）、`intel_save_controller.gd`（`list_saves()`/`delete_save()`）、`system_page.gd`、`save_load_page.gd`、`check_save_path.gd`（调试工具）

#### `scripts/autoloads/world.gd`
- **class_name**: 无 | **extends**: Node | **行数**: 1994
- **功能概述**: 世界状态管理核心 autoload 单例，是整个游戏系统的中枢。负责创建新世界、加载/保存世界状态、时间推进（小时/日/月）、玩家移动与地点发现、月度结算、NPC 交互、经济系统、宠物系统、士兵系统、外交系统、家族管理、住宅购买搬迁、装备管理等几乎所有游戏逻辑。作为 Facade 模式，将调用委托给11个世界子系统。
- **引用了哪些代码**（极多）: `DataManager.load_all()`/`reload()`、`WorldState.new()`、`EventBus` 大量信号、`NpcScheduleSystem`（4个函数）、`NpcDialogueSystem.ensure_dialogue_runtime()`、`CaravanLogisticsSystem`（2个函数）、`VillageProductionSystem.settle_month()`、`EconomySystem`（5个结算函数）、`GameEventHub`（3个函数）、`Utils`（2个函数）、`WorldAppearanceSystem`（17个函数）、`LifeCycleSystem`（4个函数）、`WorldPetSystem`（4个函数）、`WorldIndustrySystem`、`WorldAIConfigSystem`（14个函数）、`WorldDiplomacySystem`（8个函数）、`WorldSoldierSystem`（7个函数）、`CaravanSystem`（4个函数）、`AuctionSystem`（3个函数）、`EconomyBridge`（14个函数）、`SanguoEventSystem.settle_events()`
- **被哪些代码引用**: 作为 autoload 单例 `World`，被整个 UI 层和控制器层广泛引用（几乎所有 UI 控制器和页面都调用 `World.xxx()` 方法）

### Core（2个）

#### `scripts/core/game_event_hub.gd`
- **class_name**: GameEventHub | **extends**: RefCounted | **行数**: 78
- **功能概述**: 游戏事件中心工具类。提供创建事件、结算事件、立即记录事件的静态方法。每个事件包含唯一ID、类型、时间戳、参与者、结果、摘要等字段。维护一个最多80条的事件队列。
- **引用了哪些代码**: `state.add_chronicle_record()`（调用 WorldState 的方法）
- **被哪些代码引用**: `world.gd`（`create_event()`/`resolve_event()`/`record_immediate_event()`）、`diplomacy_system.gd`（`record_immediate_event()`）

#### `scripts/core/world_state.gd`
- **class_name**: WorldState | **extends**: RefCounted | **行数**: 892
- **功能概述**: 世界状态数据模型核心类。定义了游戏世界的全部状态变量（时间、玩家信息、地点、NPC、家族、王国、产业、物品、图鉴、商队、拍卖、宠物、士兵、外交关系、编年记录等约60个字段）。提供从 JSON 数据初始化、序列化/反序列化、NPC 运行时补全、城镇-村庄网络生成、外交初始化等功能。
- **引用了哪些代码**: `NpcScheduleSystem.ensure_npc_runtime()`、`NpcDialogueSystem.ensure_dialogue_runtime()`
- **被哪些代码引用**: `world.gd`（`WorldState.new()`）、`save_manager.gd`（动态 load 后调用 `from_dictionary()`）

### Economy（6个）

#### `scripts/economy/market_pricing.gd`
- **class_name**: MarketPricing | **extends**: RefCounted | **行数**: 261
- **功能概述**: 市场定价子系统。负责计算物品基础价格（支持递归配方成本计算）、获取市场单元库存、全地图库存与平均库存、市场当前价格及完整价格明细。价格公式综合考虑本地库存、全地图库存、本地需求、王国政策卡修正等因素。
- **引用了哪些代码**: 无外部脚本引用（纯计算逻辑）
- **被哪些代码引用**: `economy_system.gd`（委托所有定价函数）、`tax_and_settlement.gd`（`get_market_price()`）、`trading_system.gd`（`preview_market_transaction()`）

#### `scripts/economy/trading_system.gd`
- **class_name**: TradingSystem | **extends**: RefCounted | **行数**: 85
- **功能概述**: 市场交易子系统。负责实际的买入/卖出操作（修改地点库存与市场金币）、玩家随身物品重量计算、最大负重获取、玩家携带金钱查询、本地家族资金查询、市场总可用金钱计算、花费金钱（优先扣随身，不足扣家族资源）。
- **引用了哪些代码**: `MarketPricing.preview_market_transaction()`
- **被哪些代码引用**: `economy_system.gd`（委托所有交易函数）

#### `scripts/economy/tax_and_settlement.gd`
- **class_name**: TaxAndSettlement | **extends**: RefCounted | **行数**: 377
- **功能概述**: 税收与结算子系统。负责月度人头税/土地税/粮税/家族税结算、本地产业月度生产结算（投入消耗、产出增加、利润分配）、NPC 产业投资/撤资管理、武器军需管制随机判定、士兵俸禄结算、原材料产地每月自动补充市场库存、家族个人资金按权重分配给成员。
- **引用了哪些代码**: `MarketPricing.get_market_price()`
- **被哪些代码引用**: `economy_system.gd`（委托所有税收结算函数）

#### `scripts/economy/economy_system.gd`
- **class_name**: EconomySystem | **extends**: RefCounted | **行数**: 170
- **功能概述**: 经济系统向后兼容委托层。所有业务逻辑已拆分至三个子系统（MarketPricing、TradingSystem、TaxAndSettlement），本文件保留所有公开函数签名，内部委托调用子系统，确保现有调用方无需修改。还保留了 `discard_goods()` 和 `settle_caravan_with_family()` 两个未分配到子系统的函数。
- **引用了哪些代码**: `MarketPricing`（10个函数）、`TradingSystem`（8个函数）、`TaxAndSettlement`（9个函数）
- **被哪些代码引用**: `world.gd`（5个结算函数）、`caravan_logistics_system.gd`（4个函数）、`village_production_system.gd`（3个函数）

#### `scripts/economy/caravan_logistics_system.gd`
- **class_name**: CaravanLogisticsSystem | **extends**: RefCounted | **行数**: 566
- **功能概述**: 商队物流系统。负责商队的月度结算：构建运输需求、确保必要的商队路线、按利润规划月度路线、计算劫掠概率与损失、管理商队规模伸缩、在停靠站执行交易。包含完整的商队创建、清理、资金补充、劫掠模拟逻辑。
- **引用了哪些代码**: `EconomySystem`（`get_market_price()`/`buy_from_market()`/`sell_to_market()`/`get_market_location_id()`）；`state.add_chronicle_record()`
- **被哪些代码引用**: `world.gd`（`ensure_default_caravans()`/`settle_month()`）、`caravan_system.gd`（`trade_at_stop()`）

#### `scripts/economy/village_production_system.gd`
- **class_name**: VillageProductionSystem | **extends**: RefCounted | **行数**: 105
- **功能概述**: 村庄生产子系统。负责村庄/门派村的月度原材料产出结算。根据村庄户数和产出上限计算总产能，按物品价格压力调整产出权重，保证基础产出底线后按权重分配剩余产能。
- **引用了哪些代码**: `EconomySystem`（`get_market_location_id()`/`get_item_base_price()`/`get_market_price()`）
- **被哪些代码引用**: `world.gd`（`settle_month()`）

### NPC（2个）

#### `scripts/npc/npc_dialogue_system.gd`
- **class_name**: NpcDialogueSystem | **extends**: RefCounted | **行数**: 134
- **功能概述**: NPC 对话系统。负责初始化 NPC 对话运行时数据、获取 NPC 开场白、回复玩家消息并记录对话历史、生成 AI 对话文本（当前为模板占位）、构建 DeepSeek API 请求 payload、提交 AI 回复、获取对话提示词预览。
- **引用了哪些代码**: 读取 `res://data/ai_prompts/dialogue/npc_dialogue_default.md`
- **被哪些代码引用**: `world_state.gd`（`ensure_dialogue_runtime()`）、`world.gd`（`ensure_dialogue_runtime()`）、`ai_config_system.gd`（`get_opening()`/`reply_to_player()`/`build_deepseek_payload()`/`commit_ai_reply()`）

#### `scripts/npc/npc_schedule_system.gd`
- **class_name**: NpcScheduleSystem | **extends**: RefCounted | **行数**: 305
- **功能概述**: NPC 日程与移动系统。负责初始化 NPC 运行时数据、按时间表更新 NPC 场景位置（白天出行/晚间酒馆/夜间住宅）、NPC 地图移动（含坐骑速度加成）、NPC 有目的出行（产业视察、家族拜访、游历）、到达后处理（产业增资、游历花费与关系提升）、NPC 间配对关系维护。
- **引用了哪些代码**: 无外部脚本引用（直接操作 state 字典）
- **被哪些代码引用**: `world_state.gd`（`ensure_npc_runtime()`）、`world.gd`（`ensure_npc_runtime()`/`update_npc_movement()`/`update_npc_positions()`/`get_npcs_at_scene()`）

### World 子系统（11个）

#### `scripts/world/ai_config_system.gd`
- **class_name**: WorldAIConfigSystem | **extends**: RefCounted | **行数**: 148
- **功能概述**: AI 配置管理系统，负责 AI 对话/事件/外交/内政等提示词的加载与持久化。提供 NPC 对话的快捷方法，以及各类 AI 提示词的获取（支持自定义提示词覆盖默认文件提示词）。
- **引用了哪些代码**: `NpcDialogueSystem`（4个函数通过 class_name）；读取 `res://data/ai_prompts/` 下5个 `.md` 文件；读写 `user://ai_*.json` 配置文件
- **被哪些代码引用**: `world.gd`（14个委托函数）

#### `scripts/world/appearance_system.gd`
- **class_name**: WorldAppearanceSystem | **extends**: RefCounted | **行数**: 171
- **功能概述**: NPC 外观数据管理系统。负责确保所有 NPC 拥有完整外观数据（身体模板、面部、发型、装备视觉等），支持按性别/角色生成默认外观、随机化外观、合并外观默认值。
- **引用了哪些代码**: 无外部脚本依赖（纯操作 state 字典数据）
- **被哪些代码引用**: `world.gd`（17个委托函数）

#### `scripts/world/auction_system.gd`
- **class_name**: AuctionSystem | **extends**: RefCounted | **行数**: 120
- **功能概述**: 拍卖交易系统。支持玩家在拍卖行挂售物品（自动定价为基础价2倍）、从地点拍卖行购买物品、购买拍卖列表中的物品（支持指定价格）、以及每小时结算到期拍卖。
- **引用了哪些代码**: `EconomySystem.get_item_base_price()`；`EventBus.notice_requested`/`world_state_changed`
- **被哪些代码引用**: `world.gd`（3个委托函数）

#### `scripts/world/caravan_system.gd`
- **class_name**: CaravanSystem | **extends**: RefCounted | **行数**: 174
- **功能概述**: 商队管理系统。负责商队移动更新、商队交易（在停靠地点低买高卖）、玩家与商队交互（打劫/购买）、以及每6小时结算一次商队贸易。
- **引用了哪些代码**: `EconomySystem`（4个函数）、`CaravanLogisticsSystem.trade_at_stop()`；`EventBus`
- **被哪些代码引用**: `world.gd`（4个委托函数）

#### `scripts/world/diplomacy_system.gd`
- **class_name**: WorldDiplomacySystem | **extends**: RefCounted | **行数**: 167
- **功能概述**: 外交关系系统。管理家族间和王国间的外交关系（关系值 -100~100），支持各种外交行动（联姻、宣战、禁运等），王国关系变化会按比例扩散到下属家族。
- **引用了哪些代码**: `Utils.relation_key()`、`GameEventHub.record_immediate_event()`；`EventBus`
- **被哪些代码引用**: `world.gd`（8个委托函数）

#### `scripts/world/economy_bridge.gd`
- **class_name**: EconomyBridge | **extends**: RefCounted | **行数**: 213
- **功能概述**: 经济系统桥接层，为 UI 提供统一的经济操作接口。封装了背包重量计算、金币管理、市场买卖、物品丢弃、市场库存/价格查询、交易预览、家族资金申请与转账等功能。
- **引用了哪些代码**: `EconomySystem`（10个函数）、`WorldPetSystem._change_companion_count()`；`EventBus`
- **被哪些代码引用**: `world.gd`（14个委托函数）

#### `scripts/world/industry_system.gd`
- **class_name**: WorldIndustrySystem | **extends**: RefCounted | **行数**: 361
- **功能概述**: 产业经营系统。支持购买产业蓝图、应用蓝图创建新产业、管家AI生成产业蓝图和原材料探索、产业线升级、投资/撤资产业、构建月结算产业报表。
- **引用了哪些代码**: `EconomySystem.get_item_base_price()`
- **被哪些代码引用**: `world.gd`（`get_industries_for_location()`）

#### `scripts/world/life_cycle_system.gd`
- **class_name**: LifeCycleSystem | **extends**: RefCounted | **行数**: 331
- **功能概述**: NPC 生命周期管理系统。负责初始化 NPC 的寿命、婚姻、继承、灵根等字段；每日结算怀孕和生育；年度结算年龄增长和死亡判定；子嗣属性继承（带变异）；玩家死亡时由继承人接掌家族。
- **引用了哪些代码**: `EventBus`（`notice_requested`/`world_state_changed`）
- **被哪些代码引用**: `world.gd`（4个委托函数）

#### `scripts/world/pet_system.gd`
- **class_name**: WorldPetSystem | **extends**: RefCounted | **行数**: 177
- **功能概述**: 宠物/同伴管理系统。管理玩家同伴列表、宠物捕捉（委托给 PetCaptureSystem）、捕捉次数限制、宠物实例构建、物品/图鉴发现记录。
- **引用了哪些代码**: `PetCaptureSystem`（2个函数）、`EconomySystem.get_item_base_price()`；`EventBus`
- **被哪些代码引用**: `world.gd`（4个委托函数）、`economy_bridge.gd`（`_change_companion_count()`）

#### `scripts/world/sanguo_event_system.gd`
- **class_name**: SanguoEventSystem | **extends**: RefCounted | **行数**: 65
- **功能概述**: 三国历史大事件系统。内置7个历史事件（黄巾之乱184年~魏蜀吴建国220-222年），每月检查是否到期触发。触发判定结合系统AI评分，连续失败2次后强制触发。
- **引用了哪些代码**: 无外部脚本依赖（纯操作 state 字典数据）
- **被哪些代码引用**: `world.gd`（`settle_events()`）

#### `scripts/world/soldier_system.gd`
- **class_name**: WorldSoldierSystem | **extends**: RefCounted | **行数**: 127
- **功能概述**: 士兵招募与升级系统。管理玩家士兵单位，支持从村庄招募村民兵（消耗金币和村庄户数）、兵种升级（消耗金币并锁定对应装备）。
- **引用了哪些代码**: `EventBus`（`notice_requested`/`world_state_changed`）
- **被哪些代码引用**: `world.gd`（7个委托函数）

### Character + Companions + Utils（3个）

#### `scripts/character/character_sprite_manager.gd`
- **class_name**: CharacterSpriteManager | **extends**: Node2D | **行数**: 305
- **功能概述**: 角色精灵管理器（场景节点组件）。负责从精灵表配置加载纹理、创建 SpriteFrames 动画、管理动作切换。支持装备层叠加和骑乘系统。
- **引用了哪些代码**: `World.get_sprite_sheet_config()`；运行时 `load(sheet_path)` 加载纹理
- **被哪些代码引用**: 通过 class_name 在 `.tscn` 场景文件中引用

#### `scripts/companions/pet_capture_system.gd`
- **class_name**: PetCaptureSystem | **extends**: RefCounted | **行数**: 103
- **功能概述**: 宠物捕捉核心逻辑系统。根据地点类型和配置的区域 encounters 进行加权随机抽取遭遇。捕捉成功率受稀有度修正、玩家属性加成，消耗8点体力。
- **引用了哪些代码**: 无外部脚本依赖（纯操作 state 字典数据）
- **被哪些代码引用**: `pet_system.gd`（`get_capture_areas()`/`attempt_capture()`）

#### `scripts/utils.gd`
- **class_name**: Utils | **extends**: RefCounted | **行数**: 85
- **功能概述**: 通用工具函数库。提供加权随机选择、列表截断、货物字典格式化、数组转字典、百科条目规范化、排序关系键生成、游戏时间格式化等7个静态方法。
- **引用了哪些代码**: 无外部脚本依赖
- **被哪些代码引用**: `diplomacy_system.gd`（`relation_key()`）、`world.gd`（`array_to_dictionary()`/`normalize_codex_entries()`）

### UI 层

#### UI Art（2个）

##### `scripts/ui/art/art_asset_resolver.gd`
- **class_name**: ArtAssetResolver | **extends**: RefCounted | **行数**: 28
- **功能概述**: 美术资源路径解析器，提供 `resolve()` 和 `load_texture()` 静态方法，用于安全地加载贴图资源。当指定路径不存在时自动回退到预设兜底资源。
- **引用了哪些代码**: 无外部脚本依赖；直接 `load()` 资源路径
- **被哪些代码引用**: 被 **30处** preload 引用（几乎所有控制器和页面）

##### `scripts/ui/art/ui_icon_registry.gd`
- **class_name**: UiIconRegistry | **extends**: RefCounted | **行数**: 36
- **功能概述**: UI 图标注册表，维护中文标签到图标资源路径的映射字典（21个条目）。提供 `path_for_label()` 静态方法。
- **引用了哪些代码**: 无外部脚本依赖
- **被哪些代码引用**: `ui_kit.gd`（preload，调用 `path_for_label()`）

#### UI Components（13个）

##### `scripts/ui/components/ui_kit.gd`
- **class_name**: UiKit | **extends**: RefCounted | **行数**: 136
- **功能概述**: UI 工具箱，提供 `make_button()`、`make_stat_segment()`、`make_action_row()`、`make_section_header()`、`make_button_row()` 等静态工厂方法。
- **引用了哪些代码**: preload `art_asset_resolver.gd`、`ui_icon_registry.gd`
- **被哪些代码引用**: 被 **30处** preload 引用

##### `scripts/ui/components/expandable_entry.gd`
- **class_name**: ExpandableEntry | **extends**: PanelContainer | **行数**: 250
- **功能概述**: 通用可展开/折叠条目组件。支持嵌套、悬停高亮、展开指示器、带按钮的详情行。
- **引用了哪些代码**: preload `ui_tokens.gd`
- **被哪些代码引用**: `pet_page.gd`、`kingdom_page.gd`、`family_page.gd`、`intel_page.gd`、`team_page.gd`

##### `scripts/ui/components/scene_entry_card.gd`
- **class_name**: SceneEntryCard | **extends**: Button | **行数**: 32
- **功能概述**: 场景入口卡片按钮组件，维护场景 ID 到卡片图片路径的映射字典（11种）。
- **引用了哪些代码**: preload `art_asset_resolver.gd`
- **被哪些代码引用**: 被 **10处** preload 引用

##### `scripts/ui/components/ledger_shell.gd`
- **class_name**: LedgerShell | **extends**: HBoxContainer | **行数**: 68
- **功能概述**: 三栏式账本布局外壳组件（导航栏 + 内容滚动区 + 详情滚动区）。
- **引用了哪些代码**: 无外部脚本依赖
- **被哪些代码引用**: 被 **10处** preload 引用

##### `scripts/ui/components/character_display.gd`
- **class_name**: CharacterDisplay | **extends**: Control | **行数**: 150
- **功能概述**: 可复用的 2D 角色展示组件，展示角色模型和 6 个装备槽位。
- **引用了哪些代码**: `World.get_npc(char_id)`
- **被哪些代码引用**: 通过场景 `.tscn` 文件实例化使用

##### `scripts/ui/components/entity_card.gd`
- **class_name**: EntityCard | **extends**: Button | **行数**: 139
- **功能概述**: 实体卡片组件，展示 NPC/角色信息，包含头像、名称、角色、关系标签、四维属性和操作按钮。
- **引用了哪些代码**: 无外部脚本依赖
- **被哪些代码引用**: 通过场景 `.tscn` 文件实例化使用

##### `scripts/ui/components/item_row.gd`
- **class_name**: ItemRow | **extends**: Button | **行数**: 104
- **功能概述**: 物品行组件，展示物品图标、名称、稀有度、数量、价格和操作按钮。
- **引用了哪些代码**: 无外部脚本依赖
- **被哪些代码引用**: 通过场景 `.tscn` 文件实例化使用

##### `scripts/ui/components/radar_chart.gd`
- **class_name**: RadarChart | **extends**: Control | **行数**: 140
- **功能概述**: 六维雷达图组件，使用 Polygon2D 绘制三层网格环、轴线和数据多边形。
- **引用了哪些代码**: 无外部脚本依赖
- **被哪些代码引用**: 通过代码直接实例化使用

##### `scripts/ui/components/resource_entry.gd`
- **class_name**: ResourceEntry | **extends**: HBoxContainer | **行数**: 53
- **功能概述**: 资源条目组件，展示资源名称、数值（支持万/亿格式化）和变化量。
- **引用了哪些代码**: 无外部脚本依赖
- **被哪些代码引用**: 通过场景 `.tscn` 文件实例化使用

##### `scripts/ui/components/scene_movement_controller.gd`
- **class_name**: SceneMovementController | **extends**: RefCounted | **行数**: 144
- **功能概述**: 统一的场景移动和时间控制器，处理 WASD/鼠标点击移动、碰撞检测、脚步声回调。
- **引用了哪些代码**: `World.is_paused()`、`World.set_paused(false)`
- **被哪些代码引用**: `tavern_scene.gd`（preload）

##### `scripts/ui/components/stat_row.gd`
- **class_name**: StatRow | **extends**: HBoxContainer | **行数**: 39
- **功能概述**: 属性行组件，展示属性名称、数值和可选的进度条。
- **引用了哪些代码**: 无外部脚本依赖
- **被哪些代码引用**: 通过场景 `.tscn` 文件实例化使用

##### `scripts/ui/components/team_list_item.gd`
- **class_name**: TeamListItem | **extends**: PanelContainer | **行数**: 143
- **功能概述**: 队伍列表项组件，支持 PLAYER/NPC/SOLDIER 三种类型。
- **引用了哪些代码**: preload `ui_tokens.gd`
- **被哪些代码引用**: 通过场景 `.tscn` 文件实例化使用

##### `scripts/ui/components/empty_state.gd`
- **class_name**: EmptyState | **extends**: VBoxContainer | **行数**: 38
- **功能概述**: 空状态占位组件，用于列表/页面无数据时展示提示信息。
- **引用了哪些代码**: 无外部脚本依赖
- **被哪些代码引用**: 通过场景 `.tscn` 文件实例化使用

#### UI Navigation（4个）

##### `scripts/ui/navigation/ui_page.gd`
- **class_name**: UiPage | **extends**: Control | **行数**: 40
- **功能概述**: UI 页面基类，定义页面生命周期接口（`on_show`/`on_hide`/`refresh`/`reset_page_state`）和缓存策略枚举（4种）。
- **引用了哪些代码**: 无外部脚本依赖
- **被哪些代码引用**: `ui_router.gd`（引用 CachePolicy 枚举）、`ui_cache_policy.gd`（引用 CachePolicy 枚举）；所有页面场景根脚本均继承此基类

##### `scripts/ui/navigation/ui_cache_policy.gd`
- **class_name**: UiCachePolicy | **extends**: RefCounted | **行数**: 9
- **功能概述**: UI 页面缓存策略常量定义文件，将枚举值映射为语义化常量（PERMANENT/FEATURE_PAGE/LOCATION_SCENE/TRANSIENT）。
- **引用了哪些代码**: preload `ui_page.gd`（引用 CachePolicy 枚举）
- **被哪些代码引用**: 通过 class_name 全局直接使用常量

##### `scripts/ui/navigation/ui_page_registry.gd`
- **class_name**: UiPageRegistry | **extends**: RefCounted | **行数**: 25
- **功能概述**: UI 页面注册表，维护所有页面 ID 到场景路径的映射字典（18个页面）。
- **引用了哪些代码**: 无外部脚本依赖；引用多个 `.tscn` 场景路径
- **被哪些代码引用**: `game_shell.gd`（preload，调用 `register_all()`）

##### `scripts/ui/navigation/ui_router.gd`
- **class_name**: UiRouter | **extends**: Node | **行数**: 98
- **功能概述**: UI 路由器，管理页面导航的核心组件。提供页面注册、打开（含缓存管理）、关闭、返回上一页、清除缓存等功能。维护导航历史栈。
- **引用了哪些代码**: preload `ui_page.gd`（引用 CachePolicy 枚举）
- **被哪些代码引用**: `game_shell.gd`（通过 `%UiRouter` 节点引用）；测试文件

#### UI Theme（2个）

##### `scripts/ui/theme/ui_tokens.gd`
- **class_name**: UiTokens | **extends**: RefCounted | **行数**: 24
- **功能概述**: UI 设计令牌定义文件，集中管理全局颜色常量（10种）、间距常量、圆角、边框宽度和布局断点。
- **引用了哪些代码**: 无外部脚本依赖
- **被哪些代码引用**: 被 **48处** preload 引用，是项目中引用最广泛的文件之一

##### `scripts/ui/theme/ui_theme_factory.gd`
- **class_name**: UiThemeFactory | **extends**: RefCounted | **行数**: 35
- **功能概述**: UI 主题工厂，提供 `build_theme()` 静态方法构建全局 Theme 对象。
- **引用了哪些代码**: preload `ui_tokens.gd`
- **被哪些代码引用**: 被 **29处** preload 引用

#### UI Helpers（2个）

##### `scripts/ui/helpers/format_utils.gd`
- **class_name**: FormatUtils | **extends**: RefCounted | **行数**: 368
- **功能概述**: 格式化工具类，提供大量静态方法将游戏数据字典转换为人类可读的中文文本。涵盖背包物品、送礼标签、NPC 位置摘要、属性字典、稀有度、六维属性、持股信息、地点/产业列表、关系字典、装备字典等30+个格式化方法。
- **引用了哪些代码**: `World`（`get_item()`/`get_npc()`/`get_location()`/`get_family()`/`get_all_npcs()`/`get_item_base_price()`/`has_world()` 等）
- **被哪些代码引用**: 被 **28处** preload 引用

##### `scripts/ui/helpers/ui_helpers.gd`
- **class_name**: UiHelpers | **extends**: RefCounted | **行数**: 183
- **功能概述**: UI 辅助工具类，提供创建等距边距容器、填充菜单按钮行、添加按钮/标签/输入框、清除子节点、设置按钮禁用状态等便捷方法。
- **引用了哪些代码**: preload `ui_theme_factory.gd`、`ui_kit.gd`；`World.has_world()`
- **被哪些代码引用**: 被 **28处** preload 引用

#### UI Controllers（31个）

**冗余路由器（6个）**:

##### `scripts/ui/controllers/family_controller.gd` 【冗余 — 纯转发路由器】
- **class_name**: FamilyController | **extends**: RefCounted | **行数**: 100
- **功能概述**: 家族管理控制器的路由器。所有静态函数纯转发到 `FamilyTabsController` 和 `FamilyBusinessController` 两个子控制器。
- **引用了哪些代码**: preload `family_tabs_controller.gd`、`family_business_controller.gd`
- **被哪些代码引用**: `main_screen.gd`、`intel_controller.gd`、`main_menu_controller.gd`、`main_map_controller.gd`、`location_scene_controller.gd`、`main_modal_controller.gd`、`debug_controller.gd`

##### `scripts/ui/controllers/kingdom_controller.gd` 【冗余 — 纯转发路由器】
- **class_name**: KingdomController | **extends**: RefCounted | **行数**: 88
- **功能概述**: 王国管理控制器的路由器。所有静态函数纯转发到 `KingdomTabsController` 和 `KingdomBusinessController`。
- **引用了哪些代码**: preload `kingdom_tabs_controller.gd`、`kingdom_business_controller.gd`
- **被哪些代码引用**: `main_screen.gd`、`intel_controller.gd`、`main_menu_controller.gd`、`main_map_controller.gd`、`location_scene_controller.gd`、`main_modal_controller.gd`、`debug_controller.gd`

##### `scripts/ui/controllers/intel_controller.gd` 【冗余 — 纯转发路由器】
- **class_name**: 无 | **extends**: 无 | **行数**: 121
- **功能概述**: 情报系统路由器。所有函数纯转发到 `IntelDataController`、`IntelCodexController`、`IntelSaveController` 三个子控制器。
- **引用了哪些代码**: preload 上述三个子控制器 + 多个工具类（部分未使用）
- **被哪些代码引用**: `main_screen.gd`

##### `scripts/ui/controllers/location_services_controller.gd` 【冗余 — 纯转发路由器】
- **class_name**: 无 | **extends**: 无 | **行数**: 113
- **功能概述**: 地点服务路由器。所有函数纯转发到 `TavernController`、`HomeController`、`CaravanController` 三个子控制器。
- **引用了哪些代码**: preload 上述三个子控制器
- **被哪些代码引用**: `main_screen.gd`

##### `scripts/ui/controllers/npc_interaction_controller.gd` 【冗余 — 纯转发路由器】
- **class_name**: 无 | **extends**: 无 | **行数**: 140
- **功能概述**: NPC 交互路由器。所有函数纯转发到 `NpcDialogueController`、`NpcDuelController`、`NpcGiftController` 三个子控制器。
- **引用了哪些代码**: preload 上述三个子控制器
- **被哪些代码引用**: `main_screen.gd`

##### `scripts/ui/controllers/war_battle_controller.gd` 【冗余 — 纯转发路由器】
- **class_name**: 无 | **extends**: 无 | **行数**: 111
- **功能概述**: 战争战斗路由器。所有函数纯转发到 `WarBattleUiController`、`WarBattleLogicController`、`WarBattleInputController` 三个子控制器。
- **引用了哪些代码**: preload 上述三个子控制器
- **被哪些代码引用**: `main_screen.gd`、`main_ui_build_controller.gd`

**未使用文件（1个）**:

##### `scripts/ui/controllers/shared_deps.gd` 【未使用 — 设计为共享依赖但无任何文件引用】
- **class_name**: 无 | **extends**: 无 | **行数**: 17
- **功能概述**: 集中管理7个常用工具类的 preload 引用，设计意图是避免各 Controller 重复书写。但实际未被任何文件使用。
- **引用了哪些代码**: preload 了 `ui_theme_factory.gd`/`ui_tokens.gd`/`ui_kit.gd`/`scene_entry_card.gd`/`ledger_shell.gd`/`art_asset_resolver.gd`/`format_utils.gd`/`ui_helpers.gd`
- **被哪些代码引用**: 无（0个文件引用）

**有效业务控制器（24个）**:

##### `scripts/ui/controllers/caravan_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 221
- **功能概述**: 商队与招募士兵子控制器。处理商队列表展示、商队详情、商队交易、村庄招募士兵等 UI 逻辑。
- **引用了哪些代码**: preload 6个基础工具（`ui_theme_factory.gd`/`ui_tokens.gd`/`ui_kit.gd`/`art_asset_resolver.gd`/`format_utils.gd`/`ui_helpers.gd`）；调用 `World` 获取商队/村庄/士兵数据；调用 `EventBus`/`AudioManager`
- **被哪些代码引用**: `location_services_controller.gd`（路由器转发）、`main_screen.gd`（间接引用）

##### `scripts/ui/controllers/debug_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 91
- **功能概述**: 开发调试面板子控制器。提供调试命令入口（如重新加载数据、触发事件、修改状态等）。
- **引用了哪些代码**: preload 6个基础工具；调用 `World`/`DataManager`/`EventBus`/`AudioManager`
- **被哪些代码引用**: `main_screen.gd`

##### `scripts/ui/controllers/family_business_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 252
- **功能概述**: 家族业务操作子控制器。处理家族资金管理、成员操作、族长继承、家族产业关联等 UI 逻辑。
- **引用了哪些代码**: preload 6个基础工具；调用 `World` 获取/修改家族数据；调用 `EventBus.world_state_changed`
- **被哪些代码引用**: `family_controller.gd`（路由器转发）

##### `scripts/ui/controllers/family_tabs_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 269
- **功能概述**: 家族标签页路由和族谱图子控制器。处理家族页面的标签切换和族谱可视化展示。
- **引用了哪些代码**: preload 6个基础工具；调用 `World` 获取家族/成员数据；调用 `FormatUtils` 格式化显示
- **被哪些代码引用**: `family_controller.gd`（路由器转发）

##### `scripts/ui/controllers/home_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 157
- **功能概述**: 住宅/休息/村庄资源点子控制器。处理玩家住宅操作（休息恢复体力、购买搬迁）、村庄资源点展示。
- **引用了哪些代码**: preload 6个基础工具；调用 `World` 获取住宅/村庄数据；调用 `EventBus`/`AudioManager`
- **被哪些代码引用**: `location_services_controller.gd`（路由器转发）

##### `scripts/ui/controllers/intel_codex_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 270
- **功能概述**: 图鉴/百科子控制器。处理图鉴页面的标签切换、已发现条目展示、详情查看。
- **引用了哪些代码**: preload 6个基础工具；调用 `World` 获取图鉴数据；调用 `AudioManager`
- **被哪些代码引用**: `intel_controller.gd`（路由器转发）

##### `scripts/ui/controllers/intel_data_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 265
- **功能概述**: 数据情报子控制器。处理情报页面的数据标签（NPC列表、地点列表、物品列表等）展示和筛选。
- **引用了哪些代码**: preload 6个基础工具；调用 `World` 获取 NPC/地点/物品数据；调用 `AudioManager`
- **被哪些代码引用**: `intel_controller.gd`（路由器转发）

##### `scripts/ui/controllers/intel_save_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 62
- **功能概述**: 存档管理子控制器。处理存档列表展示、存档加载、存档删除。
- **引用了哪些代码**: preload 6个基础工具；调用 `SaveManager.list_saves()`/`delete_save()`；调用 `Game.load_saved_game()`；调用 `AudioManager`
- **被哪些代码引用**: `intel_controller.gd`（路由器转发）

##### `scripts/ui/controllers/kingdom_business_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 323
- **功能概述**: 王国业务操作子控制器。处理王国政策卡管理、王国资金、税收设定、外交行动发起等 UI 逻辑。
- **引用了哪些代码**: preload 6个基础工具；调用 `World` 获取/修改王国数据；调用 `EventBus.world_state_changed`/`AudioManager`
- **被哪些代码引用**: `kingdom_controller.gd`（路由器转发）

##### `scripts/ui/controllers/kingdom_tabs_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 192
- **功能概述**: 王国标签页路由和家族关系图子控制器。处理王国页面的标签切换和家族关系可视化。
- **引用了哪些代码**: preload 6个基础工具；调用 `World` 获取王国/家族数据；调用 `FormatUtils`
- **被哪些代码引用**: `kingdom_controller.gd`（路由器转发）

##### `scripts/ui/controllers/location_scene_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 297
- **功能概述**: 地点场景子控制器。处理进入地点后的场景入口卡片展示、NPC 列表、地点服务入口等 UI 构建。
- **引用了哪些代码**: preload 6个基础工具 + `scene_entry_card.gd`/`ledger_shell.gd`；调用 `World` 获取地点/NPC数据；调用 `EventBus`/`AudioManager`
- **被哪些代码引用**: `main_screen.gd`

##### `scripts/ui/controllers/main_hud_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 232
- **功能概述**: 顶部HUD刷新控制器。负责顶部状态栏（时间、金币、体力、粮食等）的实时数据刷新。
- **引用了哪些代码**: preload 6个基础工具；调用 `World` 获取玩家状态数据；调用 `FormatUtils` 格式化数值
- **被哪些代码引用**: `main_screen.gd`

##### `scripts/ui/controllers/main_map_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 551
- **功能概述**: 大地图核心控制器。处理世界地图展示、地点标记、玩家移动（点击/键盘）、旅行时间计算、到达地点逻辑、地图音效等。是最大的控制器之一。
- **引用了哪些代码**: preload 6个基础工具 + `art_asset_resolver.gd`；调用 `World` 移动/地点/旅行相关方法；调用 `AudioManager`（`play()`/`play_loop()`/`stop_loop()`）；调用 `EventBus`
- **被哪些代码引用**: `main_screen.gd`

##### `scripts/ui/controllers/main_menu_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 191
- **功能概述**: 主菜单和功能面板控制器。处理大地图上的功能菜单（家族、王国、情报、背包、宠物、队伍等入口）的构建和交互。
- **引用了哪些代码**: preload 6个基础工具 + 多个路由器（`FamilyController`/`KingdomController`/`IntelController`）；调用 `World`/`AudioManager`
- **被哪些代码引用**: `main_screen.gd`

##### `scripts/ui/controllers/main_modal_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 116
- **功能概述**: 模态弹窗系统控制器。管理各类确认对话框、NPC详情弹窗、物品详情弹窗等的显示和关闭。
- **引用了哪些代码**: preload 6个基础工具；调用 `World` 获取数据；调用 `AudioManager`
- **被哪些代码引用**: `main_screen.gd`

##### `scripts/ui/controllers/main_ui_build_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 346
- **功能概述**: UI节点构建控制器。提供大量 UI 节点构建辅助方法（标签、按钮、滚动容器、分隔线等），被各控制器广泛使用。
- **引用了哪些代码**: preload 6个基础工具；调用 `World`/`AudioManager`/`EventBus`
- **被哪些代码引用**: `main_screen.gd`、`war_battle_controller.gd`（路由器转发）

##### `scripts/ui/controllers/market_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 385
- **功能概述**: 市场交易控制器。处理市场页面 UI 构建、物品列表展示、买卖操作、价格预览、交易确认等完整交易流程。
- **引用了哪些代码**: preload 6个基础工具；调用 `World`（通过 EconomyBridge）获取市场/价格/库存数据；调用 `FormatUtils` 格式化物品信息；调用 `AudioManager`
- **被哪些代码引用**: `main_screen.gd`

##### `scripts/ui/controllers/npc_dialogue_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 211
- **功能概述**: NPC对话子控制器。处理 NPC 对话 UI 的构建、消息历史展示、玩家输入、AI 回复显示。
- **引用了哪些代码**: preload 6个基础工具；调用 `World` 获取 NPC 对话数据；调用 `AudioManager`
- **被哪些代码引用**: `npc_interaction_controller.gd`（路由器转发）

##### `scripts/ui/controllers/npc_duel_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 163
- **功能概述**: NPC武斗/智斗子控制器。处理 NPC 对决（武力/智力比拼）的 UI 构建和战斗逻辑。
- **引用了哪些代码**: preload 6个基础工具；调用 `World` 获取 NPC 属性数据；调用 `AudioManager`
- **被哪些代码引用**: `npc_interaction_controller.gd`（路由器转发）

##### `scripts/ui/controllers/npc_gift_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 304
- **功能概述**: NPC送礼/交互/事件/外交子控制器。处理 NPC 送礼选择、关系变化、NPC 事件触发、外交提议等交互 UI。
- **引用了哪些代码**: preload 6个基础工具；调用 `World` 获取 NPC/物品/关系数据；调用 `EventBus.world_state_changed`/`AudioManager`
- **被哪些代码引用**: `npc_interaction_controller.gd`（路由器转发）

##### `scripts/ui/controllers/tavern_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 212
- **功能概述**: 酒馆子控制器。处理酒馆场景的 UI 构建（NPC 列表、酒馆服务、环境音控制）。
- **引用了哪些代码**: preload 6个基础工具；调用 `World` 获取酒馆/NPC数据；调用 `AudioManager.play_ambient()`/`stop_ambient()`
- **被哪些代码引用**: `location_services_controller.gd`（路由器转发）

##### `scripts/ui/controllers/war_battle_input_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 182
- **功能概述**: 战争战斗输入处理子控制器。处理战争战斗中的玩家输入（选择阵型、发动技能、撤退等）。
- **引用了哪些代码**: preload 6个基础工具；调用 `World` 获取战斗数据；调用 `AudioManager`
- **被哪些代码引用**: `war_battle_controller.gd`（路由器转发）

##### `scripts/ui/controllers/war_battle_logic_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 411
- **功能概述**: 战争战斗核心逻辑子控制器。处理战斗计算（伤害、阵型加成、士气）、回合推进、胜负判定等核心战斗逻辑。
- **引用了哪些代码**: preload 6个基础工具；调用 `World` 获取士兵/NPC数据；调用 `EventBus`/`AudioManager`
- **被哪些代码引用**: `war_battle_controller.gd`（路由器转发）

##### `scripts/ui/controllers/war_battle_ui_controller.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 208
- **功能概述**: 战争战斗UI构建和刷新子控制器。处理战争战斗界面的完整 UI 构建（战场布局、单位卡片、状态栏、操作按钮）和实时刷新。
- **引用了哪些代码**: preload 6个基础工具；调用 `World` 获取战斗状态；调用 `FormatUtils` 格式化单位信息；调用 `AudioManager`
- **被哪些代码引用**: `war_battle_controller.gd`（路由器转发）

所有24个有效控制器的共同特征：
- 均 preload 了 `ui_theme_factory.gd`、`ui_tokens.gd`、`ui_kit.gd`、`art_asset_resolver.gd`、`format_utils.gd`、`ui_helpers.gd` 这6个基础工具
- 均大量调用 `World.*` 方法获取/修改游戏状态
- 均被 `main_screen.gd` 直接 preload 或通过路由器间接引用

#### UI Pages（18个）

##### `scripts/ui/pages/auction_page.gd`
- **class_name**: AuctionPage | **extends**: UiPage | **行数**: 678
- **功能概述**: 拍卖行页面（含老虎机小游戏）。展示拍卖物品列表、玩家挂售管理、竞拍操作、老虎机式随机奖励小游戏。
- **引用了哪些代码**: `World`（拍卖/物品/经济数据）、`FormatUtils`、`AudioManager`、`UiTokens`
- **被哪些代码引用**: 通过 `UiPageRegistry` 注册，由 `UiRouter` 加载

##### `scripts/ui/pages/caravan_page.gd`
- **class_name**: CaravanPage | **extends**: UiPage | **行数**: 361
- **功能概述**: 商队页面。展示商队列表、商队详情（路线/货物/资金）、商队交易操作。
- **引用了哪些代码**: `World`（商队数据）、`FormatUtils`、`AudioManager`、`UiTokens`
- **被哪些代码引用**: 通过 `UiPageRegistry` 注册，由 `UiRouter` 加载

##### `scripts/ui/pages/character_page.gd`
- **class_name**: CharacterPage | **extends**: UiPage | **行数**: 2258
- **功能概述**: 角色详情页面（最大页面，含武斗/智斗小游戏）。展示 NPC 完整信息（属性、装备、关系、对话历史），包含武斗和智斗两个小游戏。
- **引用了哪些代码**: 大量 `World` 方法（NPC/物品/装备/关系）、`FormatUtils`、`AudioManager`、`UiTokens`、`RadarChart`
- **被哪些代码引用**: 通过 `UiPageRegistry` 注册，由 `UiRouter` 加载

##### `scripts/ui/pages/chronicle_page.gd`
- **class_name**: ChroniclePage | **extends**: UiPage | **行数**: 48
- **功能概述**: 史记页面（占位）。当前为简单占位实现，未来将展示编年史记录。
- **引用了哪些代码**: `AudioManager`、`UiTokens`
- **被哪些代码引用**: 通过 `UiPageRegistry` 注册，由 `UiRouter` 加载

##### `scripts/ui/pages/codex_page.gd`
- **class_name**: CodexPage | **extends**: UiPage | **行数**: 398
- **功能概述**: 图鉴百科页面（4个标签页）。展示已发现的宠物、法术、物品等图鉴条目。
- **引用了哪些代码**: `World`（图鉴数据）、`AudioManager`、`UiTokens`
- **被哪些代码引用**: 通过 `UiPageRegistry` 注册，由 `UiRouter` 加载

##### `scripts/ui/pages/family_page.gd`
- **class_name**: FamilyPage | **extends**: UiPage | **行数**: 1210
- **功能概述**: 家族管理页面（6个标签页）。展示家族概览、成员列表、资金、产业、族谱、家族事件等。
- **引用了哪些代码**: `World`（家族/成员数据）、`FormatUtils`、`EventBus.world_state_changed`、`AudioManager`、`UiTokens`、`ExpandableEntry`
- **被哪些代码引用**: 通过 `UiPageRegistry` 注册，由 `UiRouter` 加载

##### `scripts/ui/pages/feature_page.gd`
- **class_name**: FeaturePage | **extends**: UiPage | **行数**: 176
- **功能概述**: 通用功能页面模板。提供通用的功能页面框架，支持动态加载内容。
- **引用了哪些代码**: `World`、`SaveManager`
- **被哪些代码引用**: 通过 `UiPageRegistry` 注册，由 `UiRouter` 加载

##### `scripts/ui/pages/industry_page.gd`
- **class_name**: IndustryPage | **extends**: UiPage | **行数**: 782
- **功能概述**: 产业管理页面。展示玩家产业列表、产业详情（生产线/投入产出）、蓝图购买、产业升级、AI 管家操作。
- **引用了哪些代码**: `World`（产业/物品数据）、`FormatUtils`、`AudioManager`、`UiTokens`
- **被哪些代码引用**: 通过 `UiPageRegistry` 注册，由 `UiRouter` 加载

##### `scripts/ui/pages/intel_page.gd`
- **class_name**: IntelPage | **extends**: UiPage | **行数**: 1867
- **功能概述**: 情报/内政综合页面（10个标签页）。整合 NPC 情报、地点信息、物品数据、图鉴、存档管理等。
- **引用了哪些代码**: `World`（NPC/地点/物品数据）、`FormatUtils`、`AudioManager`、`UiTokens`、`ExpandableEntry`
- **被哪些代码引用**: 通过 `UiPageRegistry` 注册，由 `UiRouter` 加载

##### `scripts/ui/pages/inventory_page.gd`
- **class_name**: InventoryPage | **extends**: UiPage | **行数**: 415
- **功能概述**: 背包/装备管理页面。展示玩家物品列表、装备槽位、物品使用/丢弃/装备操作。
- **引用了哪些代码**: `World`（背包/装备数据）、`AudioManager`、`UiTokens`
- **被哪些代码引用**: 通过 `UiPageRegistry` 注册，由 `UiRouter` 加载

##### `scripts/ui/pages/kingdom_page.gd`
- **class_name**: KingdomPage | **extends**: UiPage | **行数**: 1893
- **功能概述**: 王国管理页面（10个标签页）。展示王国概览、政策卡、外交关系、下属家族、王国资金等。
- **引用了哪些代码**: `World`（王国/外交/家族数据）、`FormatUtils`、`AudioManager`、`UiTokens`、`ExpandableEntry`
- **被哪些代码引用**: 通过 `UiPageRegistry` 注册，由 `UiRouter` 加载

##### `scripts/ui/pages/market_page.gd`
- **class_name**: MarketPage | **extends**: UiPage | **行数**: 449
- **功能概述**: 市场交易页面。展示市场物品列表、价格、库存，支持买卖操作和数量选择。
- **引用了哪些代码**: `World`（市场/物品数据）、`AudioManager`、`UiTokens`
- **被哪些代码引用**: 通过 `UiPageRegistry` 注册，由 `UiRouter` 加载

##### `scripts/ui/pages/pet_page.gd`
- **class_name**: PetPage | **extends**: UiPage | **行数**: 1337
- **功能概述**: 宠物管理页面（含村野抓宠系统）。展示同伴列表、宠物详情、村野捕捉界面（区域选择、遭遇判定、捕捉操作）。
- **引用了哪些代码**: `World`（宠物/同伴数据）、`AudioManager`、`UiTokens`、`ExpandableEntry`
- **被哪些代码引用**: 通过 `UiPageRegistry` 注册，由 `UiRouter` 加载

##### `scripts/ui/pages/save_load_page.gd`
- **class_name**: SaveLoadPage | **extends**: UiPage | **行数**: 163
- **功能概述**: 存读档页面。展示存档列表（含时间/玩家信息）、新建存档、加载存档、删除存档。
- **引用了哪些代码**: `SaveManager`（存档列表/加载/删除）、`Game`（新游戏/保存/加载）、`AudioManager`、`UiTokens`
- **被哪些代码引用**: 通过 `UiPageRegistry` 注册，由 `UiRouter` 加载

##### `scripts/ui/pages/settings_page.gd`
- **class_name**: SettingsPage | **extends**: UiPage | **行数**: 143
- **功能概述**: 设置页面。提供音量控制、音效开关等设置选项。
- **引用了哪些代码**: `AudioManager`、`AudioServer`、`UiTokens`
- **被哪些代码引用**: 通过 `UiPageRegistry` 注册，由 `UiRouter` 加载

##### `scripts/ui/pages/system_page.gd`
- **class_name**: SystemPage | **extends**: UiPage | **行数**: 281
- **功能概述**: 系统页面（含暂停管理）。提供暂停/继续、保存、加载、返回主菜单、退出游戏等系统操作。
- **引用了哪些代码**: `World`（暂停状态）、`SaveManager`、`Game`（保存/加载/退出）、`AudioManager`、`UiTokens`
- **被哪些代码引用**: 通过 `UiPageRegistry` 注册，由 `UiRouter` 加载

##### `scripts/ui/pages/task_page.gd`
- **class_name**: TaskPage | **extends**: UiPage | **行数**: 70
- **功能概述**: 任务页面（占位）。当前为简单占位实现，未来将展示任务/目标系统。
- **引用了哪些代码**: `AudioManager`、`UiTokens`
- **被哪些代码引用**: 通过 `UiPageRegistry` 注册，由 `UiRouter` 加载

##### `scripts/ui/pages/team_page.gd`
- **class_name**: TeamPage | **extends**: UiPage | **行数**: 383
- **功能概述**: 队伍管理页面。展示玩家队伍（同伴/NPC/士兵），支持队伍编成和调整。
- **引用了哪些代码**: `World`（队伍/同伴/士兵数据）、`AudioManager`、`UiTokens`、`ExpandableEntry`
- **被哪些代码引用**: 通过 `UiPageRegistry` 注册，由 `UiRouter` 加载

#### UI Persistent + Popups + Shell + Tavern（6个）

##### `scripts/ui/persistent/bottom_navigation.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 21
- **功能概述**: 底部导航栏。9个页面按钮，发射 `page_requested` 信号通知路由器切换页面。
- **引用了哪些代码**: 无外部脚本依赖
- **被哪些代码引用**: 通过 `bottom_navigation.tscn` 场景实例化

##### `scripts/ui/persistent/notification_host.gd`
- **class_name**: 无 | **extends**: 无 | **行数**: 15
- **功能概述**: 通知提示组件。`show_message()` 显示消息后自动淡出消失。
- **引用了哪些代码**: 无外部脚本依赖
- **被哪些代码引用**: 通过 `notification_host.tscn` 场景实例化

##### `scripts/ui/popups/base_popup.gd`
- **class_name**: BasePopup | **extends**: 无 | **行数**: 34
- **功能概述**: 弹窗基类。定义 `accepted`/`cancelled`/`close_requested` 信号，提供统一的弹窗交互接口。
- **引用了哪些代码**: 无外部脚本依赖
- **被哪些代码引用**: 所有弹窗场景继承此基类

##### `scripts/ui/popups/popup_host.gd`
- **class_name**: PopupHost | **extends**: 无 | **行数**: 46
- **功能概述**: 弹窗管理器。维护弹窗栈，支持弹窗的打开、关闭和层级管理。
- **引用了哪些代码**: 无外部脚本依赖
- **被哪些代码引用**: 通过 `popup_host` 节点引用

##### `scripts/ui/shell/game_shell.gd`
- **class_name**: 无 | **extends**: Control | **行数**: 252
- **功能概述**: 游戏外壳/顶层容器。路由中心，`_on_page_action()` 处理所有页面间导航。管理 UiRouter、BottomNavigation、TopHUD、ContextPanel 等核心 UI 组件。
- **引用了哪些代码**: preload `ui_page_registry.gd`；引用 `%UiRouter` 节点；调用 `World`/`EventBus`/`AudioManager`
- **被哪些代码引用**: 作为入口场景 `game_shell.tscn` 的根脚本被 Godot 加载

##### `scripts/ui/tavern_scene.gd`
- **class_name**: 无 | **extends**: Control | **行数**: 607
- **功能概述**: 酒馆场景。完整2D场景实现，WASD+鼠标移动，NPC交互，酒馆服务。是项目中唯一完整实现的2D探索场景。
- **引用了哪些代码**: preload `scene_movement_controller.gd`；调用 `World` 获取酒馆/NPC数据；调用 `AudioManager.play_ambient()`/`stop_ambient()`/`play()`；调用 `EventBus`
- **被哪些代码引用**: 通过 `tavern_scene.tscn` 场景实例化

#### `scripts/ui/main_screen.gd` — 旧版UI总入口
- **class_name**: 无 | **extends**: Control | **行数**: 1324
- **功能概述**: 旧版UI总入口和路由层（兼容层）。预加载13个Controller和6个工具类。几乎所有函数体都是 `return XxxController.method(self, ...)` 的纯转发。
- **引用了哪些代码**: 13个Controller preload + 6个工具类 preload + `World`/`EventBus`/`AudioManager`/`Game`
- **被哪些代码引用**: 作为旧版主场景脚本被 Godot 加载；被 `game_shell.gd` 通过 `legacy_screen` 引用

### Tools（12个）— 全部为【开发/测试工具 — 非运行时代码】

##### `scripts/tools/art_asset_audit.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 37
- **功能概述**: 美术资源审计脚本。扫描并验证美术资源文件的完整性。
- **引用了哪些代码**: Godot 内置 `ResourceLoader`
- **被哪些代码引用**: 无（手动运行）

##### `scripts/tools/capture_ui_screens.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 63
- **功能概述**: UI截图工具SceneTree版。遍历所有 UI 页面并截图保存。
- **引用了哪些代码**: `UiPageRegistry`、`World`
- **被哪些代码引用**: 无（手动运行）

##### `scripts/tools/capture_ui_screens_node.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 144
- **功能概述**: UI截图工具Node版。更完善的 UI 截图实现，支持更多截图选项。
- **引用了哪些代码**: `UiPageRegistry`、`World`
- **被哪些代码引用**: 无（手动运行）

##### `scripts/tools/capture_verify_interfaces.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 123
- **功能概述**: 接口截图验证工具。截图并与参考图对比验证 UI 一致性。
- **引用了哪些代码**: Godot 内置图像处理
- **被哪些代码引用**: 无（手动运行）

##### `scripts/tools/check_runtime_texture.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 11
- **功能概述**: 运行时纹理加载检查。一次性调试脚本，验证纹理资源能否正常加载。
- **引用了哪些代码**: `ArtAssetResolver`
- **被哪些代码引用**: 无（一次性调试脚本）

##### `scripts/tools/check_save_path.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 37
- **功能概述**: 存档路径检查脚本。一次性调试脚本，验证存档目录和文件路径。
- **引用了哪些代码**: `SaveManager`
- **被哪些代码引用**: 无（一次性调试脚本）

##### `scripts/tools/page_screenshot_tool.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 70
- **功能概述**: 页面截图工具。功能被其他截图工具覆盖。
- **引用了哪些代码**: `UiPageRegistry`
- **被哪些代码引用**: 无（手动运行）

##### `scripts/tools/register_ui_foundation_art.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 46
- **功能概述**: UI基础美术资源注册工具。一次性数据注册脚本，将美术资源路径写入配置。
- **引用了哪些代码**: Godot 内置 `FileAccess`/`JSON`
- **被哪些代码引用**: 无（一次性数据注册）

##### `scripts/tools/verify_components.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 100
- **功能概述**: UI组件验证脚本。验证 UI 组件能否正常实例化。功能被 verify_page_runtime 覆盖。
- **引用了哪些代码**: 多个 UI 组件 class_name
- **被哪些代码引用**: 无（手动运行）

##### `scripts/tools/verify_full_load.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 133
- **功能概述**: 全量加载验证脚本。验证所有页面和组件能否完整加载。
- **引用了哪些代码**: `UiPageRegistry`、`World`、`DataManager`
- **被哪些代码引用**: 无（手动运行）

##### `scripts/tools/verify_page_runtime.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 368
- **功能概述**: 最完善的UI页面运行时验证脚本。逐页加载、截图、验证生命周期回调。
- **引用了哪些代码**: `UiPageRegistry`、`UiRouter`、`World`、`DataManager`、`UiTokens`、`UiThemeFactory`
- **被哪些代码引用**: 无（手动运行）

##### `scripts/tools/verify_system_page.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 121
- **功能概述**: 系统页迁移验证脚本。验证系统页面迁移后的功能完整性。功能被其他工具覆盖。
- **引用了哪些代码**: `UiPageRegistry`、`World`
- **被哪些代码引用**: 无（手动运行）

### Tests（10个）— 全部为【开发/测试工具 — 非运行时代码】

##### `tests/test_case.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 16
- **功能概述**: 测试基类。提供 `check()`/`finish()` 断言方法，所有测试脚本继承此基类。
- **引用了哪些代码**: 无外部脚本依赖
- **被哪些代码引用**: 所有 `tests/ui/` 下的测试脚本

##### `tests/ui/test_all_feature_scenes.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 29
- **功能概述**: 全量功能场景测试。验证所有功能场景能否正常加载。
- **引用了哪些代码**: `UiPageRegistry`
- **被哪些代码引用**: 无（手动运行）

##### `tests/ui/test_game_shell.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 22
- **功能概述**: GameShell集成测试。验证游戏外壳的页面路由功能。
- **引用了哪些代码**: `UiPageRegistry`、`UiRouter`
- **被哪些代码引用**: 无（手动运行）

##### `tests/ui/test_main_screen_layout.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 37
- **功能概述**: 主界面布局测试。验证旧版主界面的布局完整性。
- **引用了哪些代码**: `World`、`DataManager`
- **被哪些代码引用**: 无（手动运行）

##### `tests/ui/test_tavern_presentation.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 19
- **功能概述**: 酒馆呈现测试。验证酒馆场景的展示效果。
- **引用了哪些代码**: `World`
- **被哪些代码引用**: 无（手动运行）

##### `tests/ui/test_ui_components.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 33
- **功能概述**: UI组件单元测试。验证各 UI 组件能否正常实例化和使用。
- **引用了哪些代码**: 多个 UI 组件 class_name
- **被哪些代码引用**: 无（手动运行）

##### `tests/ui/test_ui_helpers.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 44
- **功能概述**: UI辅助工具测试。验证 UiHelpers 和 FormatUtils 的静态方法。
- **引用了哪些代码**: `UiHelpers`、`FormatUtils`
- **被哪些代码引用**: 无（手动运行）

##### `tests/ui/test_ui_page_lifecycle.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 19
- **功能概述**: UI页面生命周期测试。验证页面的 on_show/on_hide/refresh 回调。
- **引用了哪些代码**: `UiPageRegistry`、`UiRouter`
- **被哪些代码引用**: 无（手动运行）

##### `tests/ui/test_ui_router.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 22
- **功能概述**: UI路由器测试。验证页面注册、打开、关闭、返回等路由功能。
- **引用了哪些代码**: `UiPageRegistry`、`UiRouter`
- **被哪些代码引用**: 无（手动运行）

##### `tests/ui/test_ui_theme_factory.gd` 【开发/测试工具 — 非运行时代码】
- **class_name**: 无 | **extends**: 无 | **行数**: 34
- **功能概述**: UI主题工厂测试。验证主题构建和令牌常量的正确性。
- **引用了哪些代码**: `UiThemeFactory`、`UiTokens`
- **被哪些代码引用**: 无（手动运行）

---

## 四、场景文件（.tscn）

### 主场景与外壳
| 场景路径 | 用途 |
|---------|------|
| `scenes/shell/game_shell.tscn` | 游戏外壳/顶层容器（入口场景） |
| `scenes/main/main.tscn` | 旧版主场景（兼容） |

### 世界地图
| 场景路径 | 用途 |
|---------|------|
| `scenes/world_map/world_map.tscn` | 世界地图场景 |

### 地点与酒馆
| 场景路径 | 用途 |
|---------|------|
| `scenes/location/location_scene.tscn` | 通用地点场景 |
| `scenes/tavern/tavern_scene.tscn` | 酒馆2D场景 |

### 战斗
| 场景路径 | 用途 |
|---------|------|
| `scenes/battle/war_battle_screen.tscn` | 战争战斗界面 |

### UI 组件
| 场景路径 | 用途 |
|---------|------|
| `scenes/ui/components/empty_state.tscn` | 空状态占位组件 |
| `scenes/ui/components/entity_card.tscn` | 实体卡片组件 |
| `scenes/ui/components/expandable_entry.tscn` | 可展开条目组件 |
| `scenes/ui/components/item_row.tscn` | 物品行组件 |
| `scenes/ui/components/page_shell.tscn` | 页面外壳组件 |
| `scenes/ui/components/resource_entry.tscn` | 资源条目组件 |
| `scenes/ui/components/stat_row.tscn` | 属性行组件 |
| `scenes/ui/components/team_list_item.tscn` | 队伍列表项组件 |

### UI 页面
| 场景路径 | 用途 |
|---------|------|
| `scenes/ui/pages/auction_page.tscn` | 拍卖行页面 |
| `scenes/ui/pages/caravan_page.tscn` | 商队页面 |
| `scenes/ui/pages/character_page.tscn` | 角色详情页面 |
| `scenes/ui/pages/chronicle_page.tscn` | 史记页面 |
| `scenes/ui/pages/codex_page.tscn` | 图鉴百科页面 |
| `scenes/ui/pages/family_page.tscn` | 家族管理页面 |
| `scenes/ui/pages/industry_page.tscn` | 产业管理页面 |
| `scenes/ui/pages/intel_page.tscn` | 情报内政页面 |
| `scenes/ui/pages/intelligence_page.tscn` | 情报页面（旧版/别名） |
| `scenes/ui/pages/inventory_page.tscn` | 背包装备页面 |
| `scenes/ui/pages/kingdom_page.tscn` | 王国管理页面 |
| `scenes/ui/pages/market_page.tscn` | 市场交易页面 |
| `scenes/ui/pages/pet_page.tscn` | 宠物管理页面 |
| `scenes/ui/pages/save_load_page.tscn` | 存读档页面 |
| `scenes/ui/pages/settings_page.tscn` | 设置页面 |
| `scenes/ui/pages/system_page.tscn` | 系统页面 |
| `scenes/ui/pages/task_page.tscn` | 任务页面 |
| `scenes/ui/pages/team_page.tscn` | 队伍管理页面 |

### UI 常驻层
| 场景路径 | 用途 |
|---------|------|
| `scenes/ui/persistent/bottom_navigation.tscn` | 底部导航栏 |
| `scenes/ui/persistent/context_panel.tscn` | 上下文面板 |
| `scenes/ui/persistent/notification_host.tscn` | 通知提示组件 |
| `scenes/ui/persistent/top_hud.tscn` | 顶部HUD状态栏 |

### UI 弹窗
| 场景路径 | 用途 |
|---------|------|
| `scenes/ui/popups/base_popup.tscn` | 弹窗基类 |
| `scenes/ui/popups/confirm_dialog.tscn` | 确认对话框 |
| `scenes/ui/popups/error_dialog.tscn` | 错误对话框 |
| `scenes/ui/popups/item_detail_dialog.tscn` | 物品详情弹窗 |
| `scenes/ui/popups/npc_detail_dialog.tscn` | NPC详情弹窗 |
| `scenes/ui/popups/quantity_dialog.tscn` | 数量选择弹窗 |
| `scenes/ui/popups/reward_dialog.tscn` | 奖励弹窗 |

### 开发工具场景
| 场景路径 | 用途 |
|---------|------|
| `scenes/tools/capture_ui_screens.tscn` | UI截图工具场景 |
| `scenes/tools/capture_verify_interfaces.tscn` | 接口截图验证场景 |
| `scenes/tools/page_screenshot_tool.tscn` | 页面截图工具场景 |

---

## 五、数据配置文件（JSON/MD）

### AI 提示词（`data/ai_prompts/`）
| 文件 | 用途 |
|------|------|
| `dialogue/npc_dialogue_default.md` | NPC 对话默认提示词 |
| `events/diplomacy.md` | 外交事件 AI 提示词 |
| `events/industry_blueprint.md` | 产业蓝图 AI 提示词 |
| `events/internal_affairs.md` | 内政事件 AI 提示词 |
| `events/raw_material_exploration.md` | 原材料探索 AI 提示词 |

### 外观配置（`data/appearance/`）
| 文件 | 用途 |
|------|------|
| `paperdoll_config.json` | 纸娃娃系统配置 |
| `portrait_model_map.json` | 肖像-模型映射 |
| `sprite_sheet_config.json` | 精灵表配置 |

### 美术资源（`data/art/`）
| 文件 | 用途 |
|------|------|
| `art_asset_manifest.json` | 美术资源清单 |
| `art_prompts.json` | AI 生成美术提示词 |
| `generated_asset_sources.json` | 已生成资源来源记录 |

### 游戏基础数据（`data/`）
| 文件 | 用途 |
|------|------|
| `characters/character_presets.json` | 角色预设数据 |
| `codex/codex_base.json` | 图鉴基础数据 |
| `families/families_base.json` | 家族基础数据 |
| `industries/industry_templates.json` | 产业模板数据 |
| `items/items_base.json` | 物品基础数据 |
| `kingdoms/kingdoms_base.json` | 王国基础数据 |
| `locations/locations_base.json` | 地点基础数据 |
| `npcs/npcs_base.json` | NPC 基础数据 |
| `pets/pet_capture_config.json` | 宠物捕捉配置 |
| `soldiers/soldier_types.json` | 士兵类型数据 |
| `ui/status_bar.json` | UI 状态栏配置 |

---

## 六、素材资源

### 美术方向（`assets/art_direction/`）
美术指导文档（ART_BIBLE.md）和 AI 生成的素材表（物品图标、地点卡片、地图标记、UI 图标等）。

### 音频（`assets/audio/`）
UI 音效（点击、确认、错误、返回、面板打开等）、环境音（酒馆循环）、地图音效（移动、到达、设置目标）、产业音效（投资/撤资）、市场音效（滑块、交易确认）。附带音效设计文档和 sfxr 预设。

### 卡片（`assets/cards/`）
地点服务入口卡片图片（拍卖、住宅、产业、市场、酒馆、村庄等12张）。

### 图鉴（`assets/codex/` + `assets/codex_pixel/`）
宠物和法术的图鉴图片（原版和像素版），含已绘制和未绘制版本。

### 物品（`assets/items/`）
27种游戏物品的图标图片（原材料、成品、装备、消耗品等）。

### 地点图标（`assets/locations/`）
5种地点类型图标（庄园、秘境、门派、城镇、村庄）。

### 地图（`assets/maps/`）
3张世界地图图片（占位版、完整版、三国版）。

### 3D 模型（`assets/models/`）
4个 GLTF 占位模型（男/女 NPC、道士 NPC、玩家）。

### 2D 模型（`assets/models2d/`）
像素角色模型包（9个角色的精灵表，含玩家和各类 NPC）。

### 道具（`assets/props/`）
酒馆道具像素包（9种酒馆内物品：桌子、凳子、酒坛、油灯等）。

### 场景背景（`assets/scenes/`）
11张地点场景背景图（城镇、村庄、庄园、秘境、门派、酒馆等）。

### UI 资源（`assets/ui/`）
UI 面板背景、玩家肖像/模型图片、18个功能图标（背包、角色、家族、王国等）。

### 已弃用资源（`assets/_deprecated/`）
旧版角色模型/肖像（12种性别年龄组合）、坐骑精灵（马/麒麟各6动作）、NPC 肖像（36张）、旧版精灵表等。这些资源已不再使用，保留仅供参考。

### 调试截图（`debug/ui_screens/`）
15张 UI 界面参考截图，用于开发过程中的 UI 验证。

---

## 七、第三方插件

### anim_sheet（精灵表动画工具）
- **用途**: 编辑器内精灵表扫描、动画预览和帧管理工具
- **文件数**: 约15个

### antialiased_line2d（抗锯齿线条）
- **用途**: 提供 2D 抗锯齿线条、多边形、正多边形绘制节点
- **文件数**: 约9个

### event_audio（事件音频系统）
- **用途**: 基于事件的音频播放系统，支持音频库和事件触发
- **文件数**: 约25个（含 C# 版本和示例）

### health_hitbox_hurtbox（生命值/碰撞检测）
- **用途**: 通用生命值系统和 2D/3D 碰撞检测框架
- **文件数**: 约20个

### limboai（行为树 AI）
- **用途**: 编辑器内行为树（Behavior Tree）可视化编辑和运行时框架
- **文件数**: 约65个图标 + 核心文件

### rmsmartshape（智能形状编辑器）
- **用途**: 2D 智能形状编辑工具，支持贝塞尔曲线、碰撞体生成、纹理渲染
- **文件数**: 约80个（含文档和编辑器组件）

### sprouty_dialogs（对话编辑器）
- **用途**: 可视化对话系统编辑器，支持节点图编辑、角色管理、本地化
- **文件数**: 约120个（含编辑器 UI、事件节点、运行时节点）

### zylann.hterrain（高度图地形）
- **用途**: 3D 高度图地形编辑器，支持绘制、纹理混合、LOD、草地细节层
- **文件数**: 约100个（含 C++ 原生代码、着色器、编辑器工具）

---

## 八、架构总结

### 整体架构图

```
+-------------------------------------------------------------------+
|                        game_shell.tscn (入口)                       |
|  +----------+  +----------+  +----------+  +---------------+       |
|  | UiRouter |  | BottomNav|  |  TopHUD  |  | ContextPanel  |       |
|  +----+-----+  +----------+  +----------+  +---------------+       |
|       | page open/close                                               |
|  +----v---------------------------------------------------------+   |
|  |              18 个 UI Pages (extends UiPage)                  |   |
|  |  auction / caravan / character / codex / family / ...          |   |
|  +----+---------------------------------------------------------+   |
|       | 调用 Controller / World / FormatUtils                         |
|  +----v---------------------------------------------------------+   |
|  |           31 个 UI Controllers (静态方法)                        |   |
|  |  6个路由器 + 24个业务控制器 + 1个未使用                          |   |
|  +----+---------------------------------------------------------+   |
|       | 调用 World autoload                                          |
+-------+-----------------------------------------------------------+
|  +----v---------------------------------------------------------+   |
|  |              6 个 Autoload 单例                                |   |
|  |  World(1994行) | EventBus | DataManager | SaveManager        |   |
|  |  Game | AudioManager                                          |   |
|  +----+---------------------------------------------------------+   |
|       | 委托调用                                                    |
|  +----v---------------------------------------------------------+   |
|  |            11 个 World 子系统 (RefCounted)                     |   |
|  |  EconomySystem | DiplomacySystem | LifeCycleSystem | ...       |   |
|  |  PetSystem | SoldierSystem | IndustrySystem | ...               |   |
|  +----+---------------------------------------------------------+   |
|       | 操作                                                        |
|  +----v---------------------------------------------------------+   |
|  |            WorldState (892行, 数据模型)                         |   |
|  |  ~60个字段：时间/玩家/地点/NPC/家族/王国/产业/...               |   |
|  +---------------------------------------------------------------+   |
+-------------------------------------------------------------------+
```

### 核心设计模式

| 模式 | 应用位置 | 说明 |
|------|---------|------|
| **Autoload 单例** | EventBus, World, DataManager, SaveManager, Game, AudioManager | 全局访问点，Godot 原生支持的依赖注入方式 |
| **Facade 门面** | World.gd (1994行) | 作为世界系统的统一入口，将调用委托给11个子系统 |
| **Delegate 委托** | EconomySystem, 各 Controller 路由器 | 向后兼容层，保留旧接口签名但委托给新实现 |
| **Static Factory** | UiKit, UiThemeFactory, FormatUtils | 静态工厂方法创建 UI 组件/主题/格式化文本 |
| **Registry 注册表** | UiPageRegistry, UiIconRegistry, ArtAssetResolver | 集中管理映射关系（页面ID->场景路径、标签->图标等） |
| **Router 路由** | UiRouter, 6个 Controller 路由器 | 页面导航路由和控制器方法路由 |
| **Observer 观察者** | EventBus 信号系统 | 解耦各系统的通信，通过信号广播事件 |
| **Object Pool 对象池** | AudioManager | 复用 AudioStreamPlayer 节点，避免频繁创建销毁 |
| **Page Lifecycle** | UiPage 基类 | 定义 on_show/on_hide/refresh/reset_page_state 生命周期 |
| **Cache Policy** | UiPage + UiCachePolicy | 4种缓存策略控制页面实例的创建和销毁时机 |
| **Design Tokens** | UiTokens | 集中管理颜色/间距/圆角等设计常量，确保视觉一致性 |

### 数据流

1. **游戏启动**: `game_shell.tscn` -> Autoload 初始化 -> `DataManager.load_all()` 加载14个 JSON -> 等待玩家操作
2. **新游戏**: `Game.start_new_game()` -> `World.create_new_world()` -> `WorldState.new()` 从 JSON 初始化 -> `EventBus.game_started.emit()`
3. **时间推进**: `World.advance_hour()` -> 更新 NPC 位置/日程 -> 每日结算（生育/产业） -> 每月结算（税收/商队/外交/事件/士兵俸禄）
4. **存档**: `Game.save_current_game()` -> `World.get_serializable_state()` -> `SaveManager.save_game()` -> JSON 序列化到 `user://saves/`
5. **页面导航**: 用户点击 -> `BottomNavigation.page_requested` -> `UiRouter.open_page()` -> 查缓存/创建实例 -> `UiPage.on_show()`
6. **UI 刷新**: `World` 修改状态 -> `EventBus.world_state_changed.emit()` -> 各 Page/Controller 响应信号刷新 UI

### 代码统计

| 类别 | 文件数 | 总行数（约） |
|------|--------|-------------|
| Autoloads | 6 | ~2,389 |
| Core | 2 | ~970 |
| Economy | 6 | ~1,564 |
| NPC | 2 | ~439 |
| World 子系统 | 11 | ~2,023 |
| Character/Companions/Utils | 3 | ~493 |
| UI Art | 2 | ~64 |
| UI Components | 13 | ~1,086 |
| UI Navigation | 4 | ~172 |
| UI Theme | 2 | ~59 |
| UI Helpers | 2 | ~551 |
| UI Controllers | 31 | ~5,381 |
| UI Pages | 18 | ~11,727 |
| UI Persistent/Popups/Shell/Tavern | 6 | ~1,575 |
| main_screen.gd | 1 | ~1,324 |
| Tools | 12 | ~1,152 |
| Tests | 10 | ~275 |
| **合计** | **~131** | **~31,744** |
