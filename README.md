# OKX Smart

Verify every trade before execution.

OKX Smart is a deterministic financial copilot and risk firewall for OKX trade intents. It does not promise profit and does not generate blind buy/sell signals. It verifies whether a proposed trade should happen by checking market regime, price structure, liquidity, derivatives data, risk-reward, position sizing, portfolio exposure, data freshness and execution safety.

## Architecture

- `apps/api`: FastAPI API, OpenAPI docs, persistence, health checks and ASP/A2MCP manifest.
- `apps/web`: Next.js interface for demo, trade analysis, decision result, wallet guard, stress test and receipt lookup.
- `packages/quant_engine`: deterministic indicators, structure and regime scoring.
- `packages/risk_engine`: hard failures, position sizing, decision thresholds and live trading protection.
- `packages/okx_adapter`: public OKX market data adapter with retry and controlled demo fallback.
- `packages/receipt_engine`: canonical JSON and SHA-256 Proof-of-Decision receipts.

## Official Documentation Used

- OKX A2MCP guide: https://web3.okx.com/onchainos/dev-docs/okxai/howtomcp
- OKX ASP registration: https://web3.okx.com/onchainos/dev-docs/okxai/registerasp
- OKX x402 Python SDK: https://web3.okx.com/onchainos/dev-docs/payments/sdk-python
- OKX API v5 documentation: https://www.okx.com/docs-v5

## Requirements

- Python 3.12
- Node.js 22
- Docker and Docker Compose for container execution

## Local Install

```bash
cp .env.example .env
python -m venv .venv
.venv/Scripts/python -m pip install -r apps/api/requirements.txt
npm install
```

## Run Without Docker

```bash
.venv/Scripts/python -m uvicorn apps.api.okx_smart_api.main:app --reload --host 0.0.0.0 --port 8000
npm --workspace apps/web run dev
```

API docs:

- `http://localhost:8000/docs`
- `http://localhost:8000/redoc`
- `http://localhost:8000/openapi.json`

Web:

- `http://localhost:3000`

## Run With Docker

```bash
cp .env.example .env
docker compose up --build
```

## Environment Variables

`ENABLE_LIVE_TRADING=false` is the required safe default. Real order execution is not enabled by this MVP and must remain blocked unless live trading is deliberately implemented with credentials, confirmations, risk approval and non-demo environment controls.

Important variables:

- `APP_ENV=development`
- `DATABASE_URL=sqlite:///./okx_smart.db`
- `OKX_BASE_URL=https://www.okx.com`
- `ENABLE_LIVE_TRADING=false`
- `TRADING_MODE=ANALYSIS_ONLY`
- `PAYMENT_MODE=demo`
- `DEMO_MODE=true`
- `NEXT_PUBLIC_API_BASE_URL=http://localhost:8000`

## API Examples

```bash
curl http://localhost:8000/health
curl http://localhost:8000/api/v1/agent/manifest
```

```bash
curl -X POST http://localhost:8000/api/v1/market-regime-scan \
  -H "content-type: application/json" \
  -d '{"instrument_id":"SOL-USDT-SWAP","market_type":"swap","horizon":"intraday"}'
```

```bash
curl -X POST http://localhost:8000/api/v1/trade-decision-pack \
  -H "content-type: application/json" \
  -d '{"instrument_id":"ETH-USDT-SWAP","direction":"LONG","capital":1000,"risk_percentage":0.5,"leverage":5,"horizon":"intraday","preferred_entry":3315,"maximum_slippage_percentage":0.15,"mode":"ANALYSIS_ONLY"}'
```

## Endpoints

- `GET /health`
- `GET /ready`
- `GET /api/v1/version`
- `GET /api/v1/agent/manifest`
- `POST /api/v1/market-regime-scan`
- `POST /api/v1/trade-decision-pack`
- `POST /api/v1/wallet-exposure-guard`
- `POST /api/v1/strategy-stress-test`
- `GET /api/v1/receipts/{receipt_id}`
- `GET /api/v1/analyses/{analysis_id}`
- `POST /api/v1/demo/scenarios`
- `GET /api/v1/demo/scenarios`
- `GET /api/v1/config/public`

## OKX Integration

The free market regime scan uses public OKX v5 data:

- Candlesticks
- Order book
- Ticker
- Funding rate
- Open interest

If OKX data is unavailable and `DEMO_MODE=true`, the system uses explicit simulated demo data and marks responses with `demo=true`.

Private OKX demo endpoints are available when credentials are configured and `OKX_SIMULATED_TRADING=true`:

- `GET /api/v1/okx/demo/account-snapshot`
- `POST /api/v1/okx/demo/orders`

These endpoints require `ENABLE_LIVE_TRADING=false`. Demo order requests send the OKX simulated trading header and refuse to run when simulated trading is disabled.

## A2MCP And Payments

`/api/v1/agent/manifest` publishes the ASP service metadata and references the official OKX A2MCP documentation. Premium endpoints use x402 semantics. In local/demo mode, payment bypass is explicit via response metadata. In production, `PAYMENT_MODE=demo` is refused at startup and premium calls without `PAYMENT-SIGNATURE` return `402 Payment Required` plus `PAYMENT-REQUIRED`.

## Safety Modes

- `ANALYSIS_ONLY`: default.
- `DRY_RUN`: blocked unless safety config allows it.
- `CONFIRM_BEFORE_EXECUTION`: defined for future execution modules.
- `AUTONOMOUS_WITH_LIMITS`: defined but not enabled.

## Tests

```bash
make test
make lint
make typecheck
```

Coverage focuses on deterministic sizing, hard failures, live execution protection, receipt hashing and quant score normalization.

## Limitations

- The strategy stress test MVP returns deterministic demo metrics; historical OKX backtest ingestion is the next implementation step.
- Agentic Wallet, Onchain OS and address analysis are interface/documentation-ready but require credentials and official deployment context.
- This repository does not include real trade execution. Live trading remains disabled by default.

## Roadmap

1. Persist raw OKX snapshots for full decision reproducibility.
2. Add full OKX instrument-rule sizing for contract size, tick size, lot size and min order size.
3. Wire OKX x402 SDK middleware package in production deployment.
4. Add historical candle ingestion and walk-forward backtesting.
5. Add optional onchain receipt anchoring.

## Hackathon Demo Script

1. Open the web app.
2. Click `Run Demo Analysis`.
3. Show the decision, score, hard failures/warnings and receipt ID.
4. Submit a live public OKX market scan via API docs.
5. Lookup the receipt and show the canonical hash.
6. Explain that OKX Smart verifies the trade before execution instead of telling users what to buy.

## ASP Publication Checklist

- Public HTTPS URL configured in `PUBLIC_BASE_URL`.
- `/api/v1/agent/manifest` reachable.
- Free service tested.
- Paid service returns x402 payment requirement in production.
- Demo mode disabled in production.
- No live trading enabled by default.

## Hackathon Checklist

- Functional UI.
- Deterministic decision engine.
- Public OKX data integration.
- Receipt hash.
- Safety defaults.
- Demo scenarios.
- Docker Compose.
- Tests and CI.
