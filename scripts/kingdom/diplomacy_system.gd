extends RefCounted
class_name WorldDiplomacySystem


## 生成关系键（排序保证唯一性）
static func relation_key(a, b):
	return Utils.relation_key(a, b)


## 获取家族外交关系
static func get_family_diplomacy(state, a, b):
	if state == null:
		return {}
	state._ensure_diplomacy_state()
	return state.family_relations.get(relation_key(a, b), {"value": 0, "status": "普通", "events": []})


## 获取王国外交关系
static func get_kingdom_diplomacy(state, a, b):
	if state == null:
		return {}
	state._ensure_diplomacy_state()
	return state.kingdom_relations.get(relation_key(a, b), {"value": 0, "status": "和平", "embargo_goods": [], "events": []})


## 应用家族外交行动
static func apply_family_diplomacy_action(state, a, b, action_name):
	if state == null:
		return
	state._ensure_diplomacy_state()
	var relations = state.family_relations
	var key = relation_key(a, b)
	var rel = relations.get(key, {"value": 0, "status": "普通", "events": []})
	var delta = 0
	match String(action_name):
		"联姻", "盟好", "贸易协定", "拉拢", "认宗":
			delta = 15
		"分家":
			delta = -10
		"释怀":
			delta = 25
		"断盟", "逼宫":
			delta = -20
		"世仇", "暗杀":
			delta = -40
		"让位":
			delta = 10
		_:
			delta = 0
	rel["value"] = clampi(int(rel.get("value", 0)) + delta, -100, 100)
	rel["status"] = _family_status_from_value(int(rel.get("value", 0)))
	var events = rel.get("events", [])
	events.push_front("%s：%s，关系%s%d" % [_get_display_date(state), String(action_name), "+" if delta >= 0 else "", delta])
	while events.size() > 12:
		events.pop_back()
	rel["events"] = events
	relations[key] = rel
	state.family_relations = relations
	_add_diplomacy_event(state, "家族外交", "%s 与 %s 触发%s，关系变为%s。" % [String(state.families.get(a, {}).get("name", a)), String(state.families.get(b, {}).get("name", b)), String(action_name), String(rel.get("status", "普通"))])
	EventBus.world_state_changed.emit()


## 应用于外交行动
static func apply_kingdom_diplomacy_action(state, a, b, action_name, goods_id = ""):
	if state == null:
		return
	state._ensure_diplomacy_state()
	var relations = state.kingdom_relations
	var key = relation_key(a, b)
	var rel = relations.get(key, {"value": 0, "status": "和平", "embargo_goods": [], "events": []})
	var delta = 0
	match String(action_name):
		"结盟", "停战", "交易", "蓝图分享", "金币转让", "村庄转让", "城镇转让", "NPC转让", "家族转让", "释放":
			delta = 18
		"附属":
			delta = 8
			rel["status"] = "附属"
		"宣战":
			delta = -60
			rel["status"] = "战争"
		"弃盟", "禁运":
			delta = -25
		"走私":
			delta = -35
		_:
			delta = 0
	if String(action_name) == "禁运" and goods_id != "":
		var goods = rel.get("embargo_goods", [])
		if not goods.has(String(goods_id)):
			goods.append(String(goods_id))
		rel["embargo_goods"] = goods
	rel["value"] = clampi(int(rel.get("value", 0)) + delta, -100, 100)
	if String(action_name) != "宣战" and String(action_name) != "附属":
		rel["status"] = _kingdom_status_from_value(int(rel.get("value", 0)))
	var events = rel.get("events", [])
	events.push_front("%s：%s，关系%s%d" % [_get_display_date(state), String(action_name), "+" if delta >= 0 else "", delta])
	while events.size() > 12:
		events.pop_back()
	rel["events"] = events
	relations[key] = rel
	state.kingdom_relations = relations
	_spread_kingdom_relation_to_families(state, a, b, delta)
	_add_diplomacy_event(state, "王国外交", "%s 与 %s 触发%s，王国关系变为%s。" % [String(state.kingdoms.get(a, {}).get("name", a)), String(state.kingdoms.get(b, {}).get("name", b)), String(action_name), String(rel.get("status", "和平"))])
	EventBus.world_state_changed.emit()


## 将王国关系变化扩散到家族
static func _spread_kingdom_relation_to_families(state, a, b, delta):
	var impact = int(round(float(delta) * 0.25))
	if impact == 0:
		return
	var families_a = []
	for family in state.families.values():
		if String(family.get("kingdom_id", "")) == String(a):
			families_a.append(family)
	var families_b = []
	for family in state.families.values():
		if String(family.get("kingdom_id", "")) == String(b):
			families_b.append(family)
	var relations = state.family_relations
	for family_a in families_a:
		for family_b in families_b:
			var key = relation_key(String(family_a.get("id", "")), String(family_b.get("id", "")))
			var rel = relations.get(key, {"value": 0, "status": "普通", "events": []})
			rel["value"] = clampi(int(rel.get("value", 0)) + impact, -100, 100)
			rel["status"] = _family_status_from_value(int(rel.get("value", 0)))
			relations[key] = rel
	state.family_relations = relations


## 根据数值获取家族关系状态
static func _family_status_from_value(value):
	if value >= 55:
		return "盟好"
	if value <= -55:
		return "世仇"
	return "普通"


## 根据数值获取王国关系状态
static func _kingdom_status_from_value(value):
	if value >= 55:
		return "结盟"
	if value <= -55:
		return "战争"
	return "和平"


## 添加外交事件记录
static func _add_diplomacy_event(state, kind, text):
	var events = state.flags.get("diplomacy_events", [])
	events.push_front({"time": _get_display_date(state), "kind": kind, "text": text, "ai": "外交AI待判定/可接管"})
	while events.size() > 40:
		events.pop_back()
	state.flags["diplomacy_events"] = events
	GameEventHub.record_immediate_event(state, "外交事件", {
		"ai_type": "ai_event",
		"summary": text,
		"history_type": "diplomacy",
		"result": {"status": "resolved", "summary": text}
	})
	EventBus.notice_requested.emit(text)


## 内部辅助：获取显示日期
static func _get_display_date(state):
	if state == null:
		return "未开始"
	return "%d年%d月%d日 %02d时" % [state.current_year, state.current_month, state.current_day, state.current_hour]
