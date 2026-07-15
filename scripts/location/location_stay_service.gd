class_name LocationStayService
extends RefCounted


static func start_stay(location_id: String) -> void:
	if World.state == null:
		return
	World.state.is_staying_at_location = true
	World.state.stay_location_id = location_id
	World.state.stay_started_day = int(World.state.current_day)
	World.state.current_location_id = location_id
	World.set_paused(false)
	EventBus.world_state_changed.emit()


static func stop_stay(location_id: String = "") -> void:
	if World.state == null:
		return
	if location_id != "" and get_stay_location_id() != location_id:
		return
	World.state.is_staying_at_location = false
	World.state.stay_location_id = ""
	World.state.stay_started_day = 0
	World.set_paused(true)
	EventBus.world_state_changed.emit()


static func is_staying() -> bool:
	if World.state == null:
		return false
	return bool(World.state.is_staying_at_location)


static func get_stay_location_id() -> String:
	if World.state == null:
		return ""
	return String(World.state.stay_location_id)
