extends RefCounted
class_name UiIconRegistry

const ICONS := {
    "玩家": "res://assets/ui/icons/player.png",
    "角色": "res://assets/ui/icons/character.png",
    "队伍": "res://assets/ui/icons/party.png",
    "背包": "res://assets/ui/icons/backpack.png",
    "宠物": "res://assets/ui/icons/pet.png",
    "家族": "res://assets/ui/icons/family.png",
    "王国": "res://assets/ui/icons/kingdom.png",
    "王国资金": "res://assets/ui/icons/kingdom_coin.png",
    "个人资金": "res://assets/ui/icons/personal_coin.png",
    "个人金币": "res://assets/ui/icons/personal_coin.png",
    "家族仓库资金": "res://assets/ui/icons/warehouse.png",
    "随行粮食": "res://assets/ui/icons/grain.png",
    "声望": "res://assets/ui/icons/reputation.png",
    "凡人觉醒度": "res://assets/ui/icons/awakening.png",
    "任务": "res://assets/ui/icons/quest.png",
    "情报": "res://assets/ui/icons/intel.png",
    "系统": "res://assets/ui/icons/system.png"
}

static func path_for_label(text: String) -> String:
    var keys = ICONS.keys()
    keys.sort_custom(func(a, b):
        var a_text = String(a)
        var b_text = String(b)
        if a_text.length() != b_text.length():
            return a_text.length() > b_text.length()
        return a_text < b_text
    )
    for key in keys:
        if text.contains(String(key)):
            return String(ICONS[key])
    return ""
