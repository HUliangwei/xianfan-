extends SceneTree

const REQUIRED = [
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
	var failures = []
	for path in REQUIRED:
		if not FileAccess.file_exists(path):
			failures.append("missing: %s" % path)
			continue
		var image = Image.load_from_file(ProjectSettings.globalize_path(path))
		if image == null or image.is_empty():
			failures.append("unreadable: %s" % path)
			continue
		if image.get_width() < 64 or image.get_height() < 64:
			failures.append("undersized: %s (%dx%d)" % [path, image.get_width(), image.get_height()])
	if failures.is_empty():
		print("PASS: %d art assets" % REQUIRED.size())
		quit(0)
		return
	for failure in failures:
		push_error(failure)
	quit(1)
