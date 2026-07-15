# Deprecated compatibility wrapper.
# New code must use res://scripts/economy/industry/industry_service.gd
# This file will be removed in a future version.
extends RefCounted

const _REAL = preload("res://scripts/economy/industry/industry_service.gd")

# 转发所有 public static 方法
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

static func guess_output_name(state, text, item_type):
	return _REAL.guess_output_name(state, text, item_type)

static func invest_industry(state, industry_id, amount):
	_REAL.invest_industry(state, industry_id, amount)

static func divest_industry(state, industry_id, amount):
	_REAL.divest_industry(state, industry_id, amount)

static func redistribute_divested_player_share(state, industry, sold_value, old_expected):
	_REAL.redistribute_divested_player_share(state, industry, sold_value, old_expected)
