# Deprecated compatibility wrapper.
# New code must use res://scripts/economy/auction/auction_system.gd
# This file will be removed in a future version.
extends RefCounted

const _REAL = preload("res://scripts/economy/auction/auction_system.gd")

# 转发所有 public static 方法
static func get_auction_listings_for_location(state, location_id):
	return _REAL.get_auction_listings_for_location(state, location_id)

static func auction_sell_item(state, item_id, amount, price_override = -1):
	_REAL.auction_sell_item(state, item_id, amount, price_override)

static func auction_buy_item(state, item_id, amount):
	_REAL.auction_buy_item(state, item_id, amount)

static func buy_auction_listing(state, listing_id, amount):
	_REAL.buy_auction_listing(state, listing_id, amount)

static func buy_auction_listing_with_price(state, listing_id, amount, price_override = -1):
	_REAL.buy_auction_listing_with_price(state, listing_id, amount, price_override)

static func settle_auction_listings(state):
	_REAL.settle_auction_listings(state)
