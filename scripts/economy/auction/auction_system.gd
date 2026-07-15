extends RefCounted
class_name AuctionSystem


## 获取指定地点的拍卖列表
static func get_auction_listings_for_location(state, location_id):
	var result = []
	if state == null:
		return result
	for listing in state.auction_listings.values():
		if String(listing.get("location_id", "")) == location_id and int(listing.get("amount", 0)) > 0:
			result.append(listing)
	return result


## 挂售拍卖物品
static func auction_sell_item(state, item_id, amount, price_override = -1):
	if state == null:
		return
	var count = min(max(0, int(amount)), int(state.inventory.get(item_id, 0)))
	if count <= 0:
		return
	state.inventory[item_id] = int(state.inventory.get(item_id, 0)) - count
	if int(state.inventory[item_id]) <= 0:
		state.inventory.erase(item_id)
	var location = state.get_location(state.current_location_id)
	var price = int(price_override)
	if price <= 0:
		price = int(EconomySystem.get_item_base_price(state, item_id)) * 2
	var listing_id = "auction_player_%d_%02d_%03d" % [state.current_year, state.current_month, state.auction_listings.size() + 1]
	state.auction_listings[listing_id] = {"id": listing_id, "seller_type": "player", "seller_id": state.player_family_id, "location_id": String(location.get("id", "")), "item_id": item_id, "amount": count, "price": price, "remaining_hours": 12 + randi() % 36}
	EventBus.notice_requested.emit("已挂售：%s × %d，预计等待一段时间成交。" % [item_id, count])
	EventBus.world_state_changed.emit()


## 从地点拍卖行购买物品
static func auction_buy_item(state, item_id, amount):
	if state == null:
		return
	var location = state.get_location(state.current_location_id)
	var goods = location.get("auction_goods", {})
	var prices = location.get("auction_prices", {})
	var stock = int(goods.get(item_id, 0))
	var count = min(max(0, int(amount)), stock)
	if count <= 0:
		return
	var price = int(prices.get(item_id, 1))
	var family = state.get_player_family()
	var resources = family.get("resources", {})
	var money = int(resources.get("money", 0))
	var can_buy = int(min(count, int(money / max(1, price))))
	if can_buy <= 0:
		EventBus.notice_requested.emit("金币不足。")
		return
	resources["money"] = money - can_buy * price
	family["resources"] = resources
	state.families[state.player_family_id] = family
	state.inventory[item_id] = int(state.inventory.get(item_id, 0)) + can_buy
	goods[item_id] = stock - can_buy
	location["auction_goods"] = goods
	state.locations[String(location.get("id", ""))] = location
	EventBus.world_state_changed.emit()


## 购买拍卖列表中的物品（使用默认价格）
static func buy_auction_listing(state, listing_id, amount):
	buy_auction_listing_with_price(state, listing_id, amount, -1)


## 购买拍卖列表中的物品（可指定价格）
static func buy_auction_listing_with_price(state, listing_id, amount, price_override = -1):
	if state == null:
		return
	var listing = state.auction_listings.get(listing_id, {})
	if listing.is_empty():
		return
	var count = min(max(0, int(amount)), int(listing.get("amount", 0)))
	if count <= 0:
		return
	var price = int(price_override)
	if price <= 0:
		price = int(listing.get("price", 1))
	var family = state.get_player_family()
	var resources = family.get("resources", {})
	var can_buy = int(min(count, int(int(resources.get("money", 0)) / max(1, price))))
	if can_buy <= 0:
		EventBus.notice_requested.emit("金币不足。")
		return
	resources["money"] = int(resources.get("money", 0)) - can_buy * price
	family["resources"] = resources
	state.families[state.player_family_id] = family
	var item_id = String(listing.get("item_id", ""))
	state.inventory[item_id] = int(state.inventory.get(item_id, 0)) + can_buy
	listing["amount"] = int(listing.get("amount", 0)) - can_buy
	if int(listing["amount"]) <= 0:
		state.auction_listings.erase(listing_id)
	else:
		state.auction_listings[listing_id] = listing
	EventBus.world_state_changed.emit()


## 每小时结算拍卖列表（到期退回）
static func settle_auction_listings(state):
	var completed = []
	for listing_id in state.auction_listings.keys():
		var listing = state.auction_listings[listing_id]
		if String(listing.get("seller_type", "")) != "player":
			continue
		listing["remaining_hours"] = int(listing.get("remaining_hours", 0)) - 1
		if int(listing.get("remaining_hours", 0)) <= 0:
			var family = state.get_player_family()
			var resources = family.get("resources", {})
			resources["money"] = int(resources.get("money", 0)) + int(listing.get("amount", 0)) * int(listing.get("price", 1))
			family["resources"] = resources
			state.families[state.player_family_id] = family
			completed.append(listing_id)
		else:
			state.auction_listings[listing_id] = listing
	for listing_id in completed:
		state.auction_listings.erase(listing_id)
