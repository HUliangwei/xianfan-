extends SceneTree

const ASSETS = [
	"res://assets/ui/icons/player.png", "res://assets/ui/icons/character.png", "res://assets/ui/icons/party.png", "res://assets/ui/icons/backpack.png",
	"res://assets/ui/icons/pet.png", "res://assets/ui/icons/family.png", "res://assets/ui/icons/kingdom.png", "res://assets/ui/icons/kingdom_coin.png",
	"res://assets/ui/icons/personal_coin.png", "res://assets/ui/icons/warehouse.png", "res://assets/ui/icons/grain.png", "res://assets/ui/icons/reputation.png",
	"res://assets/ui/icons/awakening.png", "res://assets/ui/icons/quest.png", "res://assets/ui/icons/intel.png", "res://assets/ui/icons/system.png",
	"res://assets/locations/town_icon.png", "res://assets/locations/village_icon.png", "res://assets/locations/sect_icon.png", "res://assets/locations/mystery_icon.png", "res://assets/locations/estate_icon.png",
	"res://assets/cards/residence.png", "res://assets/cards/market.png", "res://assets/cards/tavern.png", "res://assets/cards/home.png", "res://assets/cards/industry_park.png", "res://assets/cards/leave.png",
	"res://assets/cards/magistrate_office.png", "res://assets/cards/auction.png", "res://assets/cards/village_head_home.png", "res://assets/cards/pet_capture.png", "res://assets/cards/village_production.png",
	"res://assets/items/grain.png", "res://assets/items/wheat.png", "res://assets/items/rice.png", "res://assets/items/herb.png", "res://assets/items/hemp.png", "res://assets/items/wine.png",
	"res://assets/items/linen.png", "res://assets/items/leather_armor.png", "res://assets/items/iron_sword.png", "res://assets/items/short_bow.png", "res://assets/items/horse.png", "res://assets/items/war_horse.png",
	"res://assets/items/spirit_jade.png", "res://assets/items/ancient_scroll.png", "res://assets/items/timber.png", "res://assets/items/iron_ore.png", "res://assets/items/charcoal.png", "res://assets/items/leather.png",
	"res://assets/items/raw_silk.png", "res://assets/items/silk_cloth.png", "res://assets/items/paper.png", "res://assets/items/salt.png", "res://assets/items/tea.png", "res://assets/items/ceramic.png",
	"res://assets/items/wound_medicine.png", "res://assets/items/farm_tools.png", "res://assets/items/river_freight_token.png", "res://assets/items/escort_contract.png"
]


func _initialize():
	_register_manifest("res://data/art/art_asset_manifest.json", "manifest")
	_register_manifest("res://data/art/generated_asset_sources.json", "source")
	print("PASS: registered %d UI foundation art assets" % ASSETS.size())
	quit(0)


func _register_manifest(path, mode):
	var global_path = ProjectSettings.globalize_path(path)
	var rows = []
	if FileAccess.file_exists(path):
		var file = FileAccess.open(path, FileAccess.READ)
		var parsed = JSON.parse_string(file.get_as_text())
		if parsed is Array:
			rows = parsed
	var existing = {}
	for row in rows:
		if row is Dictionary:
			existing[String(row.get("target_path", ""))] = true
	for target in ASSETS:
		if existing.has(String(target)):
			continue
		if String(mode) == "manifest":
			rows.append({"id": "ui_foundation_" + target.get_file().get_basename(), "category": target.get_base_dir().get_file(), "target_path": target, "status": "deterministic_placeholder_integrated"})
		else:
			rows.append({"id": "ui_foundation_" + target.get_file().get_basename(), "target_path": target, "source": "deterministic UI foundation placeholder"})
	var writer = FileAccess.open(global_path, FileAccess.WRITE)
	writer.store_string(JSON.stringify(rows, "\t", false))
