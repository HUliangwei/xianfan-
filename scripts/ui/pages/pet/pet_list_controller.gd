class_name PetListController
extends RefCounted

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const ExpandableEntry = preload("res://scripts/ui/components/expandable_entry.gd")


static func refresh(page: Control) -> void:
	if not page.is_node_ready():
		return
	page.title_label.text = "宠物"
	page._clear(page.content_container)

	var companions: Dictionary = World.get_companions()
	var instances: Array = World.get_pet_instances()
	var equipped_mount_id: String = String(World.get_equipment().get("mount", ""))

	if companions.is_empty() and instances.is_empty() and equipped_mount_id == "":
		var hint = Label.new()
		hint.text = "当前没有随行宠物或已装备坐骑。\n可在村庄的抓宠/寻灵兽场景搜索，也可从市场或拍卖获得宠物和坐骑。"
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint.add_theme_color_override("font_color", Color("c8b896"))
		hint.add_theme_font_size_override("font_size", 14)
		page.content_container.add_child(hint)
		return

	# 创建左右双栏布局
	var main_hbox = HBoxContainer.new()
	main_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.content_container.add_child(main_hbox)

	# 左栏：宠物模型/图片展示区（占30%宽度）
	var left_panel = VBoxContainer.new()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_panel.custom_minimum_size = Vector2(200, 0)
	main_hbox.add_child(left_panel)

	var left_style = StyleBoxFlat.new()
	left_style.bg_color = Color(0.1, 0.065, 0.045, 0.6)
	left_style.border_color = Color(0.608, 0.427, 0.208, 0.5)
	left_style.set_border_width_all(1)
	left_style.set_corner_radius_all(6)
	left_style.content_margin_left = 12.0
	left_style.content_margin_top = 12.0
	left_style.content_margin_right = 12.0
	left_style.content_margin_bottom = 12.0
	var left_panel_container = PanelContainer.new()
	left_panel_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_panel_container.add_theme_stylebox_override("panel", left_style)
	left_panel.add_child(left_panel_container)

	var left_vbox = VBoxContainer.new()
	left_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_panel_container.add_child(left_vbox)

	var model_title = Label.new()
	model_title.text = "宠物展示"
	model_title.add_theme_font_size_override("font_size", 16)
	model_title.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	model_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left_vbox.add_child(model_title)

	var model_placeholder = TextureRect.new()
	model_placeholder.custom_minimum_size = Vector2(180, 200)
	model_placeholder.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	model_placeholder.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	model_placeholder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	model_placeholder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_vbox.add_child(model_placeholder)

	var model_hint = Label.new()
	model_hint.text = "选择宠物以查看详情"
	model_hint.add_theme_font_size_override("font_size", 12)
	model_hint.add_theme_color_override("font_color", Color(0.6, 0.55, 0.45, 1))
	model_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left_vbox.add_child(model_hint)

	# 右栏：宠物列表区（占70%宽度）
	var right_panel = VBoxContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_panel.custom_minimum_size = Vector2(400, 0)
	main_hbox.add_child(right_panel)

	var desc = Label.new()
	desc.text = "随行宠物和已装备坐骑会提供探索、护卫、感知或旅行类加成。坐骑速度会受到骑术属性影响。"
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	desc.add_theme_font_size_override("font_size", 13)
	right_panel.add_child(desc)

	# 已装备坐骑
	if equipped_mount_id != "":
		_show_equipped_mount(page, equipped_mount_id, right_panel)

	# 宠物实例列表（按物种分组为 ExpandableEntry）
	if not instances.is_empty():
		_show_pet_instances_grouped(page, instances, right_panel)

	# 同伴列表（仅在无实例时显示）
	if instances.is_empty() and not companions.is_empty():
		_show_companions(page, companions, right_panel)


static func _show_equipped_mount(page: Control, mount_id: String, parent: VBoxContainer = null) -> void:
	var container = parent if parent != null else page.content_container
	var section = page._make_section_header("已装备坐骑")
	container.add_child(section)

	var mount: Dictionary = World.get_item(mount_id)
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	container.add_child(row)

	page._add_item_icon(row, mount, mount_id)

	var label = Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.text = "%s｜稀有度：%s\n属性：%s\n速度倍率：%.2f\n%s" % [
		String(mount.get("name", mount_id)),
		page._format_rarity(String(mount.get("rarity", "common"))),
		FormatUtils.format_stats_dict(mount.get("stats", {})),
		World.get_player_mount_speed_multiplier(),
		String(mount.get("description", ""))
	]
	label.add_theme_color_override("font_color", Color("c8b896"))
	label.add_theme_font_size_override("font_size", 13)
	row.add_child(label)

	var unequip_btn = page._make_button("卸下")
	unequip_btn.pressed.connect(func():
		page._play_ui_sound("ui_confirm_trade")
		World.unequip_item("mount")
		page.refresh()
	)
	row.add_child(unequip_btn)


static func _show_pet_instances_grouped(page: Control, instances: Array, parent: VBoxContainer = null) -> void:
	var container = parent if parent != null else page.content_container
	var section = page._make_section_header("随行宠物（%d）" % instances.size())
	container.add_child(section)

	# 按物种分组
	var species_groups: Dictionary = {}  # item_id -> Array of instances
	for inst in instances:
		var iid: String = String(inst.get("item_id", ""))
		if not species_groups.has(iid):
			species_groups[iid] = []
		species_groups[iid].append(inst)

	for item_id in species_groups.keys():
		var group: Array = species_groups[item_id]
		var item: Dictionary = World.get_item(item_id)
		var is_rideable: bool = bool(item.get("is_rideable", false))

		# 第一级条目：物种
		var entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
		var entry: ExpandableEntry = entry_scene.instantiate() as ExpandableEntry
		entry.name = String(item.get("name", item_id))

		var header_label = Label.new()
		header_label.text = "%s × %d｜稀有度：%s%s" % [
			String(item.get("name", item_id)),
			group.size(),
			page._format_rarity(String(item.get("rarity", "common"))),
			"｜可骑乘" if is_rideable else ""
		]
		header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		header_label.add_theme_font_size_override("font_size", 14)
		entry.set_header([header_label])

		# 第二级：具体个体
		for inst in group:
			var grade: String = String(inst.get("grade", "普通"))
			var sv: int = int(inst.get("species_value", 0))
			var price: int = int(inst.get("price", 0))
			var inst_id: String = String(inst.get("id", ""))
			var inst_text = "└ %s｜阶级 %s｜种族值 %d｜估值 %d" % [
				String(item.get("name", item_id)),
				grade, sv, price
			]
			entry.add_detail_row_with_button(inst_text, "个体", func():
				page._play_ui_sound("ui_click")
				PetDetailController.show_pet_instance_detail(page, inst)
			)

		container.add_child(entry)


static func _show_companions(page: Control, companions: Dictionary, parent: VBoxContainer = null) -> void:
	var container = parent if parent != null else page.content_container
	var section = page._make_section_header("同伴列表")
	container.add_child(section)

	for item_id in companions.keys():
		var count: int = int(companions[item_id])
		var item: Dictionary = World.get_item(String(item_id))
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		container.add_child(row)

		page._add_item_icon(row, item, String(item_id))

		var label = Label.new()
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.text = "%s × %d｜稀有度：%s\n可骑乘：%s\n属性：%s\n%s" % [
			String(item.get("name", item_id)),
			count,
			page._format_rarity(String(item.get("rarity", "common"))),
			"是" if page._is_mount_item(item) else "否",
			FormatUtils.format_stats_dict(item.get("stats", {})),
			String(item.get("description", ""))
		]
		label.add_theme_color_override("font_color", Color("c8b896"))
		label.add_theme_font_size_override("font_size", 13)
		row.add_child(label)
