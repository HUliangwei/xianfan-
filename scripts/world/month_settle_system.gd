# Deprecated compatibility wrapper.
# New code must use res://scripts/economy/settlement/month_settle_system.gd
# This file will be removed in a future version.
extends RefCounted

const _REAL = preload("res://scripts/economy/settlement/month_settle_system.gd")

# 转发所有 public static 方法
static func settle_player_family_month(state):
	_REAL.settle_player_family_month(state)

static func record_month_resource_summary(state, family_before, player_money_before):
	_REAL.record_month_resource_summary(state, family_before, player_money_before)

static func build_industry_month_lines(state):
	return _REAL.build_industry_month_lines(state)

static func signed_amount_text(value):
	return _REAL.signed_amount_text(value)

static func settle_historical_events(state):
	_REAL.settle_historical_events(state)

static func settle_caravan_trade(state):
	_REAL.settle_caravan_trade(state)

static func caravan_trade_at_location(state, caravan_id, location_id):
	_REAL.caravan_trade_at_location(state, caravan_id, location_id)

static func settle_auction_listings(state):
	_REAL.settle_auction_listings(state)

static func record_chronicle(state, record_type, title, summary, related_ids):
	_REAL.record_chronicle(state, record_type, title, summary, related_ids)
