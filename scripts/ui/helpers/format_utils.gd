extends RefCounted
class_name FormatUtils


## 格式化背包物品（含描述）
static func format_inventory_with_descriptions(inventory: Dictionary) -> String:
	if inventory.is_empty():
		return "无"
	var lines = []
	for item_id in inventory.keys():
		var amount = int(inventory[item_id])
		if amount <= 0:
			continue
		var item = World.get_item(String(item_id))
		lines.append("%s x %d|%s" % [String(item.get("name", item_id)), amount, String(item.get("description", "暂无描述"))])
	if lines.is_empty():
		return "无"
	return "\n".join(lines)


## 格式化送礼标签列表
static func format_gift_tags(tags: Array) -> String:
	if tags.is_empty():
		return "无"
	return "、".join(tags)


## NPC 位置摘要
static func npc_location_summary(npc: Dictionary) -> String:
	var loc = World.get_location(String(npc.get("location_id", "")))
	var scene_names = {"map": "大地图", "tavern": "酒馆", "residence": "住宅", "home": "住宅"}
	var scene = String(scene_names.get(String(npc.get("current_scene", "")), String(npc.get("current_scene", "未知卡片"))))
	return "%s|%s" % [String(loc.get("name", npc.get("location_id", "未知地点"))), scene]


## NPC 显示名称（通过 ID）
static func npc_display_name(npc_id: String) -> String:
	if npc_id == "":
		return "无"
	var npc = World.get_npc(npc_id)
	return String(npc.get("name", npc_id))


## 格式化商品字典
static func format_goods_dict(goods: Dictionary) -> String:
	if goods.is_empty():
		return "无"
	var parts = []
	for item_id in goods.keys():
		if int(goods[item_id]) <= 0:
			continue
		var item = World.get_item(String(item_id))
		parts.append("%sx%d" % [String(item.get("name", item_id)), int(goods[item_id])])
	if parts.is_empty():
		return "无"
	return "、".join(parts)


## 格式化属性字典
static func format_stats_dict(stats) -> String:
	if not (stats is Dictionary):
		return "无"
	if stats.is_empty():
		return "无"
	var names = {"wisdom": "智", "body": "体", "martial": "武", "riding": "骑", "command": "统", "charm": "魅", "attack": "攻击", "defense": "防御", "durability": "耐久", "range": "射程", "speed": "速度", "carry": "负重", "guard": "护卫", "alert": "警戒", "scout": "侦察", "agility": "灵巧", "spirit_sense": "灵感", "herb_find": "寻药", "charisma": "亲和", "travel": "旅行", "auspicious": "祥瑞", "endurance": "耐力", "pursuit": "追击"}
	var parts = []
	for key in stats.keys():
		parts.append("%s %s" % [str(names.get(key, key)), str(stats[key])])
	return "、".join(parts)


## 格式化稀有度
static func format_rarity(rarity: String) -> String:
	match rarity:
		"rare":
			return "优良"
		"legendary":
			return "稀世"
		"uncommon":
			return "精巧"
		_:
			return "普通"


## 格式化角色六维属性
static func format_character_stats(stats) -> String:
	if not (stats is Dictionary):
		stats = {}
	return "智 %d|体 %d|武 %d|骑 %d|统 %d|魅 %d" % [stat_value(stats, "wisdom"), stat_value(stats, "body"), stat_value(stats, "martial"), stat_value(stats, "riding"), stat_value(stats, "command"), stat_value(stats, "charm")]


## 属性名称
static func format_stat_name(stat_id: String) -> String:
	var names = {
		"martial": "武力",
		"wisdom": "智谋",
		"intelligence": "智力",
		"cultivation": "仙法",
		"command": "统御",
		"charm": "魅力",
		"endurance": "耐力",
		"stamina": "体力",
		"riding": "骑术"
	}
	return String(names.get(stat_id, stat_id))


## 格式化持股字典
static func format_share_dict(shares: Dictionary) -> String:
	if shares.is_empty():
		return "无"
	var parts = []
	for owner_id in shares.keys():
		parts.append("%s %d%%" % [format_owner_name(String(owner_id)), int(shares[owner_id])])
	return "、".join(parts)


## 持股人名称
static func format_owner_name(owner_id: String) -> String:
	if owner_id == "common_investors":
		return "散户"
	var family = World.get_family(owner_id)
	if not family.is_empty():
		return String(family.get("name", owner_id))
	var npc = World.get_npc(owner_id)
	if not npc.is_empty():
		return String(npc.get("name", owner_id))
	return owner_id


## 格式化地点 ID 列表
static func format_location_ids(ids: Array) -> String:
	var parts = []
	for loc_id in ids:
		var loc = World.get_location(String(loc_id))
		parts.append(String(loc.get("name", loc_id)))
	return "、".join(parts)


## 格式化产业 ID 列表
static func format_industry_ids(ids: Array) -> String:
	var parts = []
	for industry_id in ids:
		var industry = World.state.local_industries.get(String(industry_id), {})
		parts.append(String(industry.get("name", industry_id)))
	return "、".join(parts)


## 格式化关系字典
static func format_relation_dict(relations: Dictionary) -> String:
	if relations.is_empty():
		return "未记录"
	var parts = []
	for family_id in relations.keys():
		var family = World.get_family(String(family_id))
		parts.append("%s %d" % [String(family.get("name", family_id)), int(relations[family_id])])
	return "、".join(parts)


## 格式化家族拥有地点
static func format_family_owned_locations(family_id: String) -> String:
	var parts = []
	for location in World.state.locations.values():
		if String(location.get("owner_family_id", "")) == family_id:
			parts.append(String(location.get("name", "")))
	return "、".join(parts)


## 格式化王国地点
static func format_kingdom_locations(kingdom_id: String) -> String:
	var parts = []
	for location in World.state.locations.values():
		if String(location.get("kingdom_id", "")) == kingdom_id:
			var family = World.get_family(String(location.get("owner_family_id", "")))
			parts.append("%s（%s）" % [String(location.get("name", "")), String(family.get("name", "无主"))])
	return "、".join(parts)


## 格式化装备字典
static func format_equipment_dict(equipment: Dictionary) -> String:
	return "武器 %s|防具 %s|坐骑 %s|饰品 %s" % [item_name(String(equipment.get("weapon", ""))), item_name(String(equipment.get("armor", ""))), item_name(String(equipment.get("mount", ""))), item_name(String(equipment.get("accessory", "")))]


## 装备槽位名称
static func equipment_slot_name(slot: String) -> String:
	match slot:
		"weapon":
			return "武器"
		"armor":
			return "防具"
		"mount":
			return "坐骑"
		"accessory":
			return "饰品"
	return String(slot)


## 物品名称（通过 ID）
static func item_name(item_id: String) -> String:
	if item_id == "":
		return "无"
	var item = World.get_item(item_id)
	return String(item.get("name", item_id))


## 槽位名称（通用）
static func slot_name(slot: String) -> String:
	var names = {"weapon": "武器", "armor": "防具", "mount": "坐骑", "accessory": "饰品"}
	return String(names.get(slot, slot))


## 格式化社交名称（朋友/敌人）
static func format_social_names(friends: bool) -> String:
	var names = []
	for npc in World.get_all_npcs().values():
		if String(npc.get("id", "")) == "player_001":
			continue
		var rel = int(npc.get("relation_to_player", 0))
		if friends and rel >= 40:
			names.append(String(npc.get("name", npc.get("id", ""))))
		elif not friends and rel <= -30:
			names.append(String(npc.get("name", npc.get("id", ""))))
	if names.is_empty():
		return "无"
	return "、".join(names.slice(0, min(6, names.size())))


## 商品默认价合计
static func goods_default_price_sum(goods: Dictionary) -> int:
	var total = 0
	for item_id in goods.keys():
		total += int(goods[item_id]) * World.get_item_base_price(String(item_id))
	return total


## 外观标签名称
static func appearance_label(key: String) -> String:
	var names = {
		"height": "身高",
		"weight": "体重",
		"shoulder": "肩宽",
		"waist": "腰围",
		"chest": "胸围",
		"hip": "髋宽",
		"leg_length": "腿长",
		"arm_length": "臂长",
		"eyes": "眼睛",
		"brows": "眉毛",
		"nose": "鼻子",
		"mouth": "嘴",
		"beard": "胡须",
		"scar": "疤痕",
		"spirit_mark": "灵纹",
		"helmet": "帽子/头盔",
		"clothes": "衣服",
		"armor": "防具",
		"gloves": "手套",
		"shoes": "鞋子",
		"accessory": "饰品",
		"weapon": "武器"
	}
	return String(names.get(key, key))


## 纸娃娃装备颜色
static func paperdoll_equipment_color(id: String) -> Color:
	var colors = {
		"underwear_plain": Color(0.78, 0.68, 0.55, 0.92),
		"robe_common_01": Color(0.61, 0.36, 0.20, 0.92),
		"robe_scholar_01": Color(0.42, 0.47, 0.38, 0.92),
		"robe_taoist_01": Color(0.28, 0.38, 0.32, 0.92)
	}
	return colors.get(id, Color(0.61, 0.36, 0.20, 0.92))


## 六维属性标签
static func six_stat_label(stat_id: String) -> String:
	var labels = {"wisdom": "智", "body": "体", "martial": "武", "riding": "骑", "command": "统", "charm": "魅"}
	return String(labels.get(stat_id, stat_id))


## 格式化市场价格明细
static func format_market_price_breakdown(breakdown: Dictionary) -> String:
	if breakdown.is_empty():
		return "市场价格：暂无数据"
	var market_location = World.get_location(String(breakdown.get("market_location_id", "")))
	var demand_basis = String(breakdown.get("demand_basis", "户口"))
	var regulated_text = "是" if bool(breakdown.get("regulated", false)) else "否"
	var policy_notes = breakdown.get("policy_notes", [])
	var policy_text = "无"
	if policy_notes is Array and not policy_notes.is_empty():
		policy_text = "、".join(policy_notes)
	return "市场单元：%s（城镇及隶属村庄合并）\n当前单价：%d\n政策默认价倍率：%.2f（%s）\n价格公式：%s\n计算：%d * (%d - %d + %d) / %d = %.2f，成交价 %d\n需求口径：本市场%s数 %d x 单位需求 %.3f = %d\n固定市场需求：%d\n是否王国管制：%s" % [
		String(market_location.get("name", breakdown.get("market_location_id", ""))),
		int(breakdown.get("price", 0)),
		float(breakdown.get("policy_multiplier", 1.0)),
		policy_text,
		String(breakdown.get("formula", "")),
		int(breakdown.get("base_price", 0)),
		int(breakdown.get("total_count", 0)),
		int(breakdown.get("local_count", 0)),
		int(breakdown.get("market_demand", 0)),
		int(breakdown.get("total_count", 1)),
		float(breakdown.get("raw_price", 0.0)),
		int(breakdown.get("price", 0)),
		demand_basis,
		int(breakdown.get("demand_source_count", 0)),
		float(breakdown.get("demand_per_unit", 0.0)),
		int(breakdown.get("local_base_demand", 0)),
		int(breakdown.get("fixed_market_demand", 0)),
		regulated_text
	]


## 格式化阶级概率
static func format_grade_probabilities(probs: Dictionary) -> String:
	if probs.is_empty():
		return "普通70%、优秀20%、稀有8%、传说2%"
	var parts = []
	for grade in ["普通", "优秀", "稀有", "传说"]:
		if probs.has(grade):
			parts.append("%s%d%%" % [grade, int(probs[grade])])
	return "、".join(parts)


## 格式化政策效果
static func format_policy_effects(card: Dictionary) -> String:
	var parts = []
	for effect in card.get("effects", []):
		if String(effect.get("type", "")) == "base_price_percent":
			var targets = []
			for t in effect.get("item_types", []):
				targets.append(String(t))
			for item_id in effect.get("item_ids", []):
				targets.append(item_name(String(item_id)))
			var sign = "+"
			var percent = float(effect.get("percent", 0))
			if percent < 0:
				sign = ""
			parts.append("%s %s%.1f%%" % ["、".join(targets), sign, percent])
		elif String(effect.get("type", "")).contains("soldier"):
			parts.append("战争修正：%s %d" % [String(effect.get("type", "")), int(effect.get("value", 0))])
	if parts.is_empty():
		return "无"
	return "；".join(parts)


# ---- 内部辅助 ----

## 读取属性值（兼容旧字段名）
static func stat_value(stats, stat_id: String) -> int:
	if not (stats is Dictionary):
		return 0
	match stat_id:
		"wisdom":
			return int(stats.get("wisdom", stats.get("intelligence", 0)))
		"body":
			return int(stats.get("body", stats.get("stamina", stats.get("endurance", 0))))
		"martial":
			return int(stats.get("martial", stats.get("force", 0)))
		"riding":
			return int(stats.get("riding", 0))
		"command":
			return int(stats.get("command", stats.get("leadership", 0)))
		"charm":
			return int(stats.get("charm", stats.get("charisma", 0)))
		_:
			return int(stats.get(stat_id, 0))
