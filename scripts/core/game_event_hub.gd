class_name GameEventHub
extends RefCounted


static func create_event(state, event_type, payload = {}):
	var event_id = "event_%d_%02d_%02d_%03d" % [
		int(state.current_year),
		int(state.current_month),
		int(state.current_day),
		int(state.flags.get("game_event_sequence", 0)) + 1
	]
	state.flags["game_event_sequence"] = int(state.flags.get("game_event_sequence", 0)) + 1
	var event = {
		"id": event_id,
		"type": String(event_type),
		"year": int(state.current_year),
		"month": int(state.current_month),
		"day": int(state.current_day),
		"hour": int(state.current_hour),
		"status": "pending",
		"ai_type": String(payload.get("ai_type", "local_rule")),
		"actor_id": String(payload.get("actor_id", "")),
		"target_id": String(payload.get("target_id", "")),
		"npc_ids": payload.get("npc_ids", []),
		"family_ids": payload.get("family_ids", []),
		"kingdom_ids": payload.get("kingdom_ids", []),
		"location_ids": payload.get("location_ids", []),
		"item_ids": payload.get("item_ids", []),
		"player_text": String(payload.get("player_text", "")),
		"known_context": payload.get("known_context", {}),
		"result": payload.get("result", {}),
		"summary": String(payload.get("summary", "")),
		"history_type": String(payload.get("history_type", event_type))
	}
	var events = state.flags.get("game_events", [])
	events.push_front(event)
	while events.size() > 80:
		events.pop_back()
	state.flags["game_events"] = events
	return event


static func resolve_event(state, event_id, result = {}):
	var events = state.flags.get("game_events", [])
	for i in range(events.size()):
		var event = events[i]
		if String(event.get("id", "")) != String(event_id):
			continue
		event["status"] = String(result.get("status", "resolved"))
		event["result"] = result
		if String(event.get("summary", "")) == "":
			event["summary"] = String(result.get("summary", "事件已结算"))
		events[i] = event
		_append_history(state, event)
		break
	state.flags["game_events"] = events


static func record_immediate_event(state, event_type, payload = {}):
	var event = create_event(state, event_type, payload)
	resolve_event(state, String(event.get("id", "")), payload.get("result", {"status": "resolved", "summary": String(payload.get("summary", ""))}))
	return event


static func _append_history(state, event):
	var summary = String(event.get("summary", "事件已结算"))
	if summary == "":
		summary = "%s已结算" % String(event.get("type", "事件"))
	state.add_chronicle_record({
		"id": "record_%d_%02d_%03d" % [int(state.current_year), int(state.current_month), state.chronicle_records.size() + 1],
		"year": int(state.current_year),
		"month": int(state.current_month),
		"day": int(state.current_day),
		"type": String(event.get("history_type", event.get("type", "game_event"))),
		"title": String(event.get("type", "事件")),
		"summary": summary,
		"related_ids": [String(event.get("id", ""))]
	})
