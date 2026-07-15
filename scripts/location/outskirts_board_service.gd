class_name OutskirtsBoardService
extends RefCounted

const TILE_NAMES: Array[String] = [
	"起点", "空地", "宝箱", "敌人",
	"草药", "野兽", "商贩", "陷阱",
	"空地", "宝箱", "敌人", "灵气异动",
	"猎户", "空地", "宝箱", "返回村口",
]


static func create_run(location_id: String) -> Dictionary:
	return {
		"location_id": location_id,
		"position": 0,
		"dice": 0,
		"tiles": TILE_NAMES.duplicate(),
		"log": ["抵达村庄郊外。"],
	}


static func roll_dice(run: Dictionary) -> int:
	var value: int = int(abs(hash(str(Time.get_ticks_msec()) + str(run.get("position", 0)))) % 6) + 1
	run["dice"] = value
	return value


static func move_player(run: Dictionary, steps: int) -> Dictionary:
	var tiles: Array = run.get("tiles", TILE_NAMES)
	var current: int = int(run.get("position", 0))
	if tiles.is_empty():
		run["position"] = 0
	else:
		run["position"] = (current + max(0, steps)) % tiles.size()
	return resolve_tile(run)


static func resolve_tile(run: Dictionary) -> Dictionary:
	var tiles: Array = run.get("tiles", TILE_NAMES)
	var pos: int = int(run.get("position", 0))
	var tile_name: String = "空地"
	if pos >= 0 and pos < tiles.size():
		tile_name = String(tiles[pos])
	var message: String = _message_for_tile(tile_name)
	var log: Array = run.get("log", [])
	log.append("%s：%s" % [tile_name, message])
	run["log"] = log
	return {"tile": tile_name, "message": message, "position": pos}


static func _message_for_tile(tile_name: String) -> String:
	match tile_name:
		"起点":
			return "从村口出发，整理行囊。"
		"宝箱":
			return "发现旧木箱，获得少量钱粮。"
		"敌人":
			return "遭遇敌人，后续可接入战斗系统。"
		"草药":
			return "采到草药，若无草药物品则按原材料记录。"
		"野兽":
			return "发现野兽踪迹，后续可接入抓宠或战斗。"
		"商贩":
			return "遇到游商，后续可接入交易。"
		"陷阱":
			return "踩中陷阱，损失少量时间或食物。"
		"灵气异动":
			return "附近灵气微动，保留为修仙事件钩子。"
		"猎户":
			return "遇见猎户，获得郊外传闻。"
		"返回村口":
			return "回到村口，可以返回地点场景。"
		_:
			return "路过空地，没有特别事件。"
