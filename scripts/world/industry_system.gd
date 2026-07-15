# Deprecated compatibility wrapper.
# New code must use res://scripts/economy/industry/industry_system.gd
# This file will be removed in a future version.
extends RefCounted

const _REAL = preload("res://scripts/economy/industry/industry_system.gd")

# 转发所有 public static 方法
static func get_industries_for_location(state, location_id):
	return _REAL.get_industries_for_location(state, location_id)

static func buy_industry_blueprint(state, industry_id):
	_REAL.buy_industry_blueprint(state, industry_id)

static func generic_industry_name(state, industry_name):
	return _REAL.generic_industry_name(state, industry_name)

static func apply_industry_blueprint(state, blueprint_id, reject_external_investment = false):
	_REAL.apply_industry_blueprint(state, blueprint_id, reject_external_investment)

static func create_butler_industry_blueprint(state, description):
	return _REAL.create_butler_industry_blueprint(state, description)

static func create_industry_line_upgrade_blueprint(state, industry_id, description):
	return _REAL.create_industry_line_upgrade_blueprint(state, industry_id, description)

static func apply_industry_line_upgrade(state, upgrade_id):
	_REAL.apply_industry_line_upgrade(state, upgrade_id)

static func discover_raw_material_by_butler(state, description):
	return _REAL.discover_raw_material_by_butler(state, description)

static func guess_output_name(text, item_type):
	return _REAL.guess_output_name(text, item_type)

static func invest_industry(state, industry_id, amount):
	_REAL.invest_industry(state, industry_id, amount)

static func divest_industry(state, industry_id, amount):
	return _REAL.divest_industry(state, industry_id, amount)

static func _redistribute_divested_player_share(state, industry, sold_value, old_expected):
	_REAL._redistribute_divested_player_share(state, industry, sold_value, old_expected)

static func build_industry_month_lines(state):
	return _REAL.build_industry_month_lines(state)
