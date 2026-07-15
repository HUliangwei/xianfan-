extends Node

const UI_BUS = "UI"
const SFX_BUS = "SFX"
const AMBIENT_BUS = "SFX"
const AUDIO_ROOT = "res://assets/audio/"
const AUDIO_EXTENSIONS = [".wav", ".mp3", ".ogg"]
const SFX_PATHS = {
	"ui_click": "ui_click_soft",
	"ui_confirm_trade": "ui_confirm_trade",
	"ui_cancel": "ui_back",
	"ui_open_panel": "ui_open_panel",
	"ui_back": "ui_back",
	"ui_error": "ui_error",
	"map_target_set": "map_target_set",
	"map_move_step": "map_move_step",
	"map_arrive": "map_arrive",
	"tavern_move_step": "tavern_move_step",
	"tavern_step_exit": "tavern_step_exit",
	"tavern_ambient_loop": "tavern_ambient_loop",
	"market_slider_tick": "market_slider_tick",
	"industry_invest": "industry_invest",
	"industry_divest": "industry_divest",
	"ledger_update": "ledger_update"
}

var ui_player: AudioStreamPlayer
var ambient_player: AudioStreamPlayer
var loop_player: AudioStreamPlayer
var sfx_pool = []
var sfx_index = 0
var _stream_cache = {}


func _ready():
	_ensure_bus(UI_BUS)
	_ensure_bus(SFX_BUS)
	ui_player = AudioStreamPlayer.new()
	ui_player.bus = UI_BUS
	add_child(ui_player)
	ambient_player = AudioStreamPlayer.new()
	ambient_player.bus = AMBIENT_BUS
	add_child(ambient_player)
	loop_player = AudioStreamPlayer.new()
	loop_player.bus = SFX_BUS
	add_child(loop_player)
	for i in range(6):
		var player = AudioStreamPlayer.new()
		player.bus = SFX_BUS
		add_child(player)
		sfx_pool.append(player)


func play_ui_click():
	play("ui_click", true)


func play(action_name, is_ui = false):
	var path = _resolve_audio_path(action_name)
	if path == "":
		return
	var stream = _get_stream(path)
	if stream == null:
		return
	if is_ui:
		ui_player.stream = stream
		ui_player.play()
		return
	var player = sfx_pool[sfx_index]
	sfx_index = (sfx_index + 1) % max(1, sfx_pool.size())
	player.stream = stream
	player.play()


func play_ambient(action_name):
	var path = _resolve_audio_path(action_name)
	if path == "" or ambient_player == null:
		return
	if ambient_player.stream != null and ambient_player.stream.resource_path == path and ambient_player.playing:
		return
	var stream = _get_stream(path)
	if stream == null:
		return
	_set_stream_loop(stream)
	ambient_player.stream = stream
	ambient_player.volume_db = -10.0
	ambient_player.play()


func play_loop(action_name, volume_db = -8.0):
	var path = _resolve_audio_path(action_name)
	if path == "" or loop_player == null:
		return
	if loop_player.stream != null and loop_player.stream.resource_path == path and loop_player.playing:
		return
	var stream = _get_stream(path)
	if stream == null:
		return
	_set_stream_loop(stream)
	loop_player.stream = stream
	loop_player.volume_db = float(volume_db)
	loop_player.play()


func is_loop_playing(action_name = ""):
	if loop_player == null or not loop_player.playing:
		return false
	if action_name == "":
		return true
	var path = _resolve_audio_path(action_name)
	return loop_player.stream != null and loop_player.stream.resource_path == path


func stop_loop():
	if loop_player != null:
		loop_player.stop()


func stop_ambient():
	if ambient_player != null:
		ambient_player.stop()


func set_bus_volume(bus_name, linear):
	var index = AudioServer.get_bus_index(bus_name)
	if index < 0:
		return
	var clamped = clamp(float(linear), 0.0, 1.0)
	AudioServer.set_bus_mute(index, clamped <= 0.01)
	if clamped > 0.01:
		AudioServer.set_bus_volume_db(index, linear_to_db(clamped))


func _get_stream(path) -> AudioStream:
	if _stream_cache.has(path):
		return _stream_cache[path]
	var stream = load(path)
	if stream != null:
		_stream_cache[path] = stream
	return stream


func _set_stream_loop(stream):
	if stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	elif stream is AudioStreamMP3:
		stream.loop = true
	elif stream is AudioStreamOggVorbis:
		stream.loop = true


func _ensure_bus(bus_name):
	if AudioServer.get_bus_index(bus_name) >= 0:
		return
	AudioServer.add_bus(AudioServer.get_bus_count())
	var index = AudioServer.get_bus_count() - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, "Master")


func _resolve_audio_path(action_name):
	var name_or_path = String(SFX_PATHS.get(action_name, action_name))
	if name_or_path.begins_with("res://"):
		if ResourceLoader.exists(name_or_path):
			return name_or_path
		return ""
	for ext in AUDIO_EXTENSIONS:
		var candidate = AUDIO_ROOT + name_or_path + ext
		if ResourceLoader.exists(candidate):
			return candidate
	return ""
