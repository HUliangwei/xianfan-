# Deprecated compatibility wrapper.
# New code must use res://scripts/character/npc_service.gd
# This file will be removed in a future version.
extends RefCounted

const _REAL = preload("res://scripts/character/npc_service.gd")

## NPC 基础修改
static func set_npc(state, npc_id, npc_data):
	_REAL.set_npc(state, npc_id, npc_data)

## NPC 关系
static func change_npc_relation(state, npc_id, delta):
	_REAL.change_npc_relation(state, npc_id, delta)

## 赠送物品
static func give_item_to_npc(state, npc_id, item_id, amount):
	return _REAL.give_item_to_npc(state, npc_id, item_id, amount)

## 赠送金钱
static func give_money_to_npc(state, npc_id, amount):
	return _REAL.give_money_to_npc(state, npc_id, amount)

## 玩家属性经验
static func add_player_stat_exp(state, stat_id, amount):
	_REAL.add_player_stat_exp(state, stat_id, amount)
