# Game Parameters

Foundation owns default game parameters and runtime overrides.

- `default_game_params.json` stores immutable project defaults.
- `game_param_schema.json` stores display names, types, ranges, editability, and descriptions.
- User overrides are written to `user://game_environment_overrides.json`.

Business systems should read values through `GameParamService` and should not hardcode tunable balance values.
