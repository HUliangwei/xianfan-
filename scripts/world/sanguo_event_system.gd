class_name SanguoEventSystem
extends RefCounted


static var EVENTS = [
	{"id": "yellow_turban_uprising", "year": 184, "month": 2, "title": "黄巾之乱", "summary": "太平道众起事，州郡震动，流民、军需与粮价都被卷入乱世。", "awakening": 8},
	{"id": "coalition_against_dong_zhuo", "year": 190, "month": 1, "title": "讨董联盟", "summary": "诸侯会盟讨伐董卓，关东商路紧张，兵器、粮草和马匹需求上升。", "awakening": 7},
	{"id": "guandu_campaign", "year": 200, "month": 2, "title": "官渡之战", "summary": "北方两强相持，粮运与情报成为胜负关键。", "awakening": 6},
	{"id": "red_cliffs_campaign", "year": 208, "month": 7, "title": "赤壁之战", "summary": "江上火起，南北格局改写，水运、药材和军械行情随之震荡。", "awakening": 6},
	{"id": "wei_founded", "year": 220, "month": 10, "title": "魏国建立", "summary": "汉室名分动摇，新朝建立，天下家族重新判断归属。", "awakening": 5},
	{"id": "shu_founded", "year": 221, "month": 4, "title": "蜀汉建立", "summary": "西南立国，汉室余脉再举旗号。", "awakening": 5},
	{"id": "wu_founded", "year": 222, "month": 10, "title": "吴国称王", "summary": "江东局势自成一方，水运和边境贸易进入新阶段。", "awakening": 5}
]


static func settle_events(state):
	var triggered = []
	var triggered_ids = state.flags.get("triggered_sanguo_events", [])
	var fail_counts = state.flags.get("sanguo_event_fail_counts", {})
	for event in EVENTS:
		var event_id = String(event.get("id", ""))
		if triggered_ids.has(event_id):
			continue
		if not _is_due(state, event):
			continue
		var fail_count = int(fail_counts.get(event_id, 0))
		var forced = fail_count >= 2
		var should_trigger = forced or _system_ai_judges_trigger(state, event, fail_count)
		if should_trigger:
			triggered_ids.append(event_id)
			fail_counts.erase(event_id)
			var awakening = int(state.flags.get("mortal_awakening", 0)) + int(event.get("awakening", 5))
			state.flags["mortal_awakening"] = awakening
			triggered.append({
				"id": event_id,
				"title": String(event.get("title", "")),
				"summary": String(event.get("summary", "")),
				"forced": forced,
				"awakening": awakening
			})
		else:
			fail_counts[event_id] = fail_count + 1
	state.flags["triggered_sanguo_events"] = triggered_ids
	state.flags["sanguo_event_fail_counts"] = fail_counts
	return triggered


static func _is_due(state, event):
	var year = int(event.get("year", 0))
	var month = int(event.get("month", 1))
	if state.current_year > year:
		return true
	if state.current_year == year and state.current_month >= month:
		return true
	return false


static func _system_ai_judges_trigger(state, event, fail_count):
	var pressure = 0
	for kingdom in state.kingdoms.values():
		var politics = kingdom.get("politics", {})
		pressure += int(politics.get("military_pressure", 0))
		pressure += 100 - int(politics.get("stability", 50))
	var score = pressure + int(event.get("awakening", 5)) * 8 + fail_count * 35 + (state.current_month * 3)
	return score % 100 >= 42
