# Sound Design Checklist

本目录用于放置游戏音效素材。当前 `AudioManager` 会按动作名自动查找同名 `.wav`、`.mp3`、`.ogg`，采样率建议 44.1kHz，响度保持克制，避免盖过界面阅读。

## UI

- `ui_click_soft.wav/mp3/ogg`：普通按钮点击，40-90ms，轻木扣或纸页触感。
- `ui_confirm_trade.wav/mp3/ogg`：市场成交，120-220ms，铜钱轻响。
- `ui_cancel.wav/mp3/ogg`：退出/取消，60-120ms，低音量布料或纸页收合。当前可由 `ui_back` 代替。
- `ui_open_panel.wav/mp3/ogg`：打开人物、家族、王国、情报面板，80-160ms。
- `ui_back.wav/mp3/ogg`：从子界面返回上一级，80-140ms。
- `ui_error.wav/mp3/ogg`：金币不足、市场金库不足、无家族等提示，120-200ms，不刺耳。

## Map And Scene

- `map_target_set.wav/mp3/ogg`：大地图点击移动或情报定位商队。
- `map_arrive.wav/mp3/ogg`：抵达城镇、村庄、商队或 NPC。
- `tavern_step_exit.wav/mp3/ogg`：酒馆点击出入口后开始离开。
- `tavern_ambient_loop.wav/mp3/ogg`：酒馆环境循环，30-60s，可选，低音量。

## Market And Industry

- `market_slider_tick.wav/mp3/ogg`：调整市场数量，极短弱反馈，可选。
- `industry_invest.wav/mp3/ogg`：产业投资。
- `industry_divest.wav/mp3/ogg`：撤资。
- `ledger_update.wav/mp3/ogg`：家族资金、产业概述刷新。

接入状态：项目已建立全局 `AudioManager` Autoload，按钮、滑杆、成交、错误、产业投资、商队、酒馆环境音都通过动作名播放，不需要每个按钮单独加载文件。

## SFXR 制作

使用 https://sfxr.me/ 的 `Click`、`Blip/select`、`Pickup/coin`、`Hit/hurt` 分类生成短音效。导出后把文件重命名为本清单中的 `.ogg` 或 `.wav`，放在 `res://assets/audio/`。项目已提供 `sfxr_presets.json`，按其中的 `id/file/use/design` 制作即可。
