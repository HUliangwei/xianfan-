extends Node

const DEFAULT_SLOT = "save_001"


func start_new_game(config = {}):
	World.create_new_world(config)


func save_current_game(slot_id = DEFAULT_SLOT):
	return SaveManager.save_game(slot_id, World.state)


func load_saved_game(slot_id = DEFAULT_SLOT):
	var loaded_state = SaveManager.load_game(slot_id)
	if loaded_state == null:
		return false
	World.set_state(loaded_state)
	return true


func has_save():
	return SaveManager.has_save(DEFAULT_SLOT)


func quit_game():
	get_tree().quit()
