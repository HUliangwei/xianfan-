# shared_deps.gd
# 共享 preload 依赖。
# 各 Controller 通过 preload 本文件来获取常用工具类引用，
# 避免每个 Controller 重复书写相同的 preload 语句。
#
# 用法（在 Controller 顶部）：
#   const Deps = preload("res://scripts/ui/controllers/shared_deps.gd")
#   Deps.FormatUtils.xxx(...)

const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const SceneEntryCard = preload("res://scripts/ui/components/scene_entry_card.gd")
const LedgerShell = preload("res://scripts/ui/components/ledger_shell.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")
