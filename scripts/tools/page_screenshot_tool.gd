extends Control

# 页面截图工具 - 在编辑器中运行此场景，自动截图所有已迁移页面
# 运行方式：在Godot编辑器中按F5运行项目，或通过命令行：
# godot --path . --path scenes/tools/page_screenshot_tool.tscn

const OUTPUT_DIR := "D:\\Desktop\\TRAE\\xianfan-sanguo\\verify_picture2"

var _pages := [
	"res://scenes/ui/pages/system_page.tscn",
	"res://scenes/ui/pages/settings_page.tscn",
	"res://scenes/ui/pages/save_load_page.tscn",
]
var _index := 0
var _current_page: Control = null


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(OUTPUT_DIR)
	theme = UiThemeFactory.build_theme()
	_capture_next()


func _capture_next() -> void:
	if _index >= _pages.size():
		print("截图完成，共 %d 页" % _pages.size())
		get_tree().quit()
		return
	
	var path: String = _pages[_index]
	var page_name := path.get_file().get_basename()
	print("截图: %s ..." % page_name)
	
	var scene := load(path)
	if scene == null:
		print("  失败: 无法加载")
		_index += 1
		_capture_next()
		return
	
	_current_page = scene.instantiate() as Control
	if _current_page == null:
		print("  失败: 无法实例化")
		_index += 1
		_capture_next()
		return
	
	_current_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_current_page)
	
	# 等待渲染
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	
	var image := get_viewport().get_texture().get_image()
	if image != null:
		var save_path := OUTPUT_DIR + "/" + page_name + ".png"
		var err := image.save_png(save_path)
		if err == OK:
			print("  已保存: " + save_path)
		else:
			print("  保存失败: 错误码 %d" % err)
	else:
		print("  失败: 无法获取视口图像")
	
	_current_page.queue_free()
	_current_page = null
	_index += 1
	_capture_next()
