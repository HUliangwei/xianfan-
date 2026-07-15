class_name PetDetailController
extends RefCounted

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")


static func show_pet_instance_detail(page: Control, inst: Dictionary) -> void:
	_remove_detail_overlay(page)
	var iid: String = String(inst.get("item_id", ""))
	var item: Dictionary = World.get_item(iid)
	var grade: String = String(inst.get("grade", "普通"))
	var sv: int = int(inst.get("species_value", 0))
	var base_sv: int = int(inst.get("base_species_value", 0))
	var lowest_sv: int = int(inst.get("lowest_species_value", 0))
	var price: int = int(inst.get("price", 0))
	var is_rideable: bool = bool(inst.get("is_rideable", false))
	var captured_at: String = String(inst.get("captured_at", "未知"))

	# 遮罩
	var overlay_dim = ColorRect.new()
	overlay_dim.color = Color(0, 0, 0, 0.5)
	overlay_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_dim.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			_remove_detail_overlay(page)
	)
	page.add_child(overlay_dim)

	# 详情面板
	var detail_overlay = PanelContainer.new()
	detail_overlay.set_anchors_preset(Control.PRESET_CENTER)
	detail_overlay.offset_left = -300
	detail_overlay.offset_top = -260
	detail_overlay.offset_right = 300
	detail_overlay.offset_bottom = 260
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.98)
	style.border_color = Color(0.608, 0.427, 0.208, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 20.0
	style.content_margin_top = 16.0
	style.content_margin_right = 20.0
	style.content_margin_bottom = 16.0
	detail_overlay.add_theme_stylebox_override("panel", style)
	page.add_child(detail_overlay)
	page.set_meta("_detail_overlay", detail_overlay)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	detail_overlay.add_child(vbox)

	# 标题
	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	vbox.add_child(header)
	var title = Label.new()
	title.text = "宠物个体｜%s" % String(item.get("name", iid))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	header.add_child(title)
	var close_btn = page._make_button("关闭")
	close_btn.pressed.connect(_remove_detail_overlay.bind(page))
	header.add_child(close_btn)

	# 宠物图片
	var icon = TextureRect.new()
	icon.custom_minimum_size = Vector2(160, 120)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var image_path: String = String(item.get("image", ""))
	if image_path == "":
		image_path = "res://assets/codex/pets/%s.png" % iid.replace("pet_", "")
	if image_path != "" and ResourceLoader.exists(image_path):
		icon.texture = load(image_path)
	vbox.add_child(icon)

	# 详细信息
	var info_text = "种族：%s\n可骑乘：%s\n阶级：%s\n个体种族值：%d\n基础种族值：%d\n最低种族值：%d\n估值：%d\n捕捉时间：%s" % [
		String(item.get("name", iid)),
		"是" if is_rideable else "否",
		grade,
		sv, base_sv, lowest_sv,
		price,
		captured_at
	]
	var info_label = Label.new()
	info_label.text = info_text
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.add_theme_color_override("font_color", Color("c8b896"))
	info_label.add_theme_font_size_override("font_size", 14)
	vbox.add_child(info_label)

	# 六维属性
	var stats: Dictionary = inst.get("stats", {})
	var stats_text = "六维：%s" % FormatUtils.format_stats_dict(stats)
	var stats_label = Label.new()
	stats_label.text = stats_text
	stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats_label.add_theme_color_override("font_color", Color("c8b896"))
	stats_label.add_theme_font_size_override("font_size", 13)
	vbox.add_child(stats_label)

	# 能力经验
	var stat_exp: Dictionary = inst.get("stat_exp", {})
	if not stat_exp.is_empty():
		var exp_parts: Array[String] = []
		for key in stat_exp.keys():
			exp_parts.append("%s:%d" % [key, int(stat_exp[key])])
		if not exp_parts.is_empty():
			var exp_label = Label.new()
			exp_label.text = "能力经验：%s" % " ".join(exp_parts)
			exp_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			exp_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
			exp_label.add_theme_font_size_override("font_size", 12)
			vbox.add_child(exp_label)


static func _remove_detail_overlay(page: Control) -> void:
	var detail_overlay = page.get_meta("_detail_overlay") if page.has_meta("_detail_overlay") else null
	if detail_overlay != null:
		if detail_overlay.get_parent() != null:
			for child in detail_overlay.get_parent().get_children():
				if child is ColorRect:
					child.queue_free()
			detail_overlay.queue_free()
		page.remove_meta("_detail_overlay")
