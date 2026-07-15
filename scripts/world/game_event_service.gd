class_name GameEventService
extends RefCounted

## 游戏事件服务 —— 从 World 中提取的事件创建/解决/记录函数
## 所有方法均为静态，接收 state 参数，可触发 EventBus。


static func create_game_event(state, event_type, payload = {}):
	if state == null:
		return {}
	return GameEventHub.create_event(state, event_type, payload)


static func resolve_game_event(state, event_id, result = {}):
	if state == null:
		return
	GameEventHub.resolve_event(state, event_id, result)
	EventBus.world_state_changed.emit()


static func record_game_event(state, event_type, payload = {}):
	if state == null:
		return {}
	var event = GameEventHub.record_immediate_event(state, event_type, payload)
	EventBus.world_state_changed.emit()
	return event
