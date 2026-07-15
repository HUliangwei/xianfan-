# Economy / Market 市场子系统

## 当前状态
- 市场定价逻辑当前位于：`scripts/economy/market_pricing.gd`
- 交易逻辑当前位于：`scripts/economy/trading_system.gd`

## 计划迁移
- `market_pricing.gd` -> `scripts/economy/market/market_pricing_service.gd`
- `trading_system.gd` -> `scripts/economy/market/trading_service.gd`

## 归属功能
- economy.market (市场交易)
- economy.location_market (地点市场)
