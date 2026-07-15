extends Node

signal game_started
signal world_state_changed
signal time_advanced(year: int, month: int, day: int, hour: int)
signal time_scale_changed(scale: int)
signal month_advanced(year: int, month: int)
signal location_entered(location_id: String)
signal travel_started(location_id: String)
signal travel_finished(location_id: String)
signal map_position_reached
signal family_resource_changed(family_id: String, resource_id: String, new_value: int)
signal npc_relation_changed(npc_id: String, new_value: int)
signal chronicle_recorded(record: Dictionary)
signal save_completed(slot_id: String)
signal load_completed(slot_id: String)
signal notice_requested(message: String)
