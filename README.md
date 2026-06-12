# AfriTrade Malawi 🇲🇼

> **Trade the Malawi Stock Exchange. Built for Malawi. Powered by mobile money.**

AfriTrade Malawi is a mobile-first digital brokerage that enables retail investors and the Malawian diaspora to buy and sell equities on the **Malawi Stock Exchange (MSE)** — funded via mobile money, no bank account required.

---

## Why Malawi?

- **MSE is structurally inaccessible** — 15 listed companies, daily volumes below MWK 50m (~USD 30k), all brokers serve only institutional/HNWI clients
- **Mobile money is the wedge** — ~7.5M mobile money accounts vs ~35% bank account ownership. Airtel Money + TNM Mpamba reach the mass market
- **Diaspora capital is untapped** — USD 1.2bn in annual remittances. Even 0.5% conversion to equity = USD 6m/year into MSE
- **Zero retail competition** — No existing broker offers a mobile-first, low-minimum, mobile-money-funded product

---

## Vision

> "Every Malawian — at home or abroad — should be able to own a piece of Malawi's economy."

We are building the simplest, cheapest, most accessible way to trade MSE equities. Micro-investing from MWK 5,000. Diaspora onboarding with GBP/ZAR/USD corridors. Bilingual in English and Chichewa.

---

## Two-Track Regulatory Strategy

### Track A — Broker Partnership (Months 1–6)
Partner with an existing RBM-registered broker-dealer to launch under their licence:
- **Target partners:** Stockbrokers Malawi Limited (SBM), Continental Capital, NBM Capital Markets
- Webara provides: technology, UX, mobile money integration, customer acquisition
- Partner provides: broker-dealer licence, trade execution, MCSD access
- Revenue split: negotiate (suggest 60/40 in favour of technology partner)

### Track B — Own Broker-Dealer Licence (Months 4–18)
Simultaneously pursue an independent licence from the Reserve Bank of Malawi:
- Engage RBM Capital Markets Supervision Division for pre-application consultation
- Meet minimum capital requirements (MWK 50–100m for broker-dealers)
- Establish compliance: compliance officer, AML/KYC systems, reporting
- Register with MSE as trading participant; open MCSD account

---

## Core Features

### Phase 1 — MVP (Months 1–6)
- [ ] MSE market data dashboard (real-time & delayed quotes)
- [ ] User registration & KYC (Malawi national ID / passport)
- [ ] Mobile money deposit & withdrawal (Airtel Money, TNM Mpamba)
- [ ] Basic buy/sell orders (market orders)
- [ ] Portfolio tracking & transaction history
- [ ] Push notifications for order execution

### Phase 2 — Growth (Months 7–12)
- [ ] Micro-investing: fractional shares from MWK 5,000 (~USD 3)
- [ ] Scheduled investing: auto-invest weekly/monthly
- [ ] Diaspora onboarding: GBP/ZAR/USD funding corridors
- [ ] Family account linking (diaspora → relatives in Malawi)
- [ ] Bilingual interface: English + Chichewa
- [ ] Financial literacy hub (in-app education)

### Phase 3 — Scale (Months 13–18)
- [ ] Limit orders
- [ ] Price alerts
- [ ] Company fundamentals & financials
- [ ] Shareholder voting platform (AGM participation)
- [ ] Market intelligence: sector analysis, earnings summaries

---

## Tech Stack

| Layer | Technology |
|---|---|
| **Frontend** | Next.js 15 (React, TypeScript, Tailwind CSS) |
| **Backend API** | Next.js API Routes + tRPC |
| **Database** | PostgreSQL (Supabase) |
| **Auth** | Supabase Auth + Malawi ID verification |
| **Payments** | Airtel Money API, TNM Mpamba API |
| **Market Data** | MSE data feed (direct or licensed provider) |
| **Hosting** | Vercel (frontend) + Supabase (backend) |
| **CI/CD** | GitHub Actions |
| **Monitoring** | Sentry |

---

## Revenue Model

| Stream | Description |
|---|---|
| **Trading commissions** | 2% per trade (buy or sell), capped at MWK 5,000 |
| **Withdrawal fees** | MWK 500 per mobile money withdrawal |
| **Diaspora premium** | Currency conversion spread (1.5%) on GBP/ZAR/USD deposits |
| **Scheduled investing** | MWK 100/month for auto-invest feature |
| **B2B API** | Licensed market data access |

---

## Estimated Capital Requirements (18 months)

| Item | Cost (USD) |
|---|---|
| Legal & regulatory (Malawian counsel, RBM applications) | 25,000–40,000 |
| Platform development (app, backend, APIs) | 60,000–100,000 |
| Mobile money integration & testing | 10,000–15,000 |
| Licence capital (RBM minimum) | 30,000–60,000 |
| Compliance infrastructure (KYC/AML, audit) | 15,000–25,000 |
| Marketing & user acquisition | 20,000–40,000 |
| Operational reserve | 40,000–60,000 |
| **Total** | **200,000–340,000** |

---

## Key MSE Listings

| Company | Ticker | Sector |
|---|---|---|
| National Bank of Malawi | NBM | Banking |
| Standard Bank Malawi | STANBANK | Banking |
| Telekom Networks Malawi | TNM | Telecoms |
| Malawi Properties Investment Company | MPICO | Property |
| Illovo Sugar Malawi | ILOVO | Agriculture |
| Press Corporation | PCL | Conglomerate |
| FMB Capital Holdings | FMBCH | Banking |
| Airtel Malawi | AIRTEL | Telecoms |

> *Note: Verify current MSE listing status before building data models.*

---

## Architecture

```
┌─────────────────────────────────────────────┐
│                  Next.js App                 │
│  ┌─────────┐ ┌──────────┐ ┌──────────────┐  │
│  │Web App  │ │Admin     │ │API Routes /  │  │
│  │(React)  │ │Dashboard │ │tRPC          │  │
│  └─────────┘ └──────────┘ └──────────────┘  │
└──────────────────┬──────────────────────────┘
                   │
        ┌──────────┼──────────────┐
        │          │              │
   ┌────▼───┐ ┌───▼────┐  ┌──────▼──────┐
   │Supabase│ │MoMo    │ │  MSE Market  │
   │(Auth + │ │APIs    │ │  Data Feed   │
   │   DB)  │ │(Airtel,│ │  (MSE or     │
   │        │ │TNM)    │ │  Broker)     │
   └────────┘ └────────┘  └──────────────┘
```

---

## Relationship to AfriTrade Ghana

AfriTrade Malawi is a sister project to [AfriTrade Ghana](https://github.com/Oswald-Benjamin/afritrade-ghana). Key differences:

| Aspect | Ghana | Malawi |
|---|---|---|
| **Exchange** | GSE (~16 listings, liquid) | MSE (~15 listings, illiquid) |
| **MoMo** | MTN MoMo (primary), Telecel, AirtelTigo | Airtel Money (primary), TNM Mpamba |
| **Strategy** | Own broker licence from day 1 | Two-track: partner first, own licence later |
| **Key differentiator** | Mobile-first retail, IPO portal | Micro-investing, diaspora corridors, Chichewa |
| **Tech** | Shared stack (Next.js, Supabase, tRPC) | Shared stack (codebase fork or monorepo) |
| **Phase 3** | Add MSE as 2nd exchange | Add GSE as 2nd exchange |

Both platforms are designed to converge into a single **pan-African trading experience** over time.

---

## Roadmap

| Quarter | Milestone |
|---|---|
| **Q3 2026** | Engage Malawian legal counsel; begin broker partner outreach |
| **Q4 2026** | Platform design; regulatory pre-consultation with RBM |
| **Q1 2027** | Broker partnership signed; begin app development |
| **Q2 2027** | Beta launch with partner broker; pilot with 50–100 testers |
| **Q3 2027** | Full public launch; diaspora features live |
| **Q4 2027** | Own broker-dealer licence; evaluate pan-African integration |

---

## Risk Analysis

| Risk | Mitigation |
|---|---|
| **Regulatory delays** (RBM licence) | Early engagement with RBM; experienced local counsel |
| **Low MSE liquidity** | Micro-investing model requires lower volumes to be viable |
| **Broker partner dependency** | Track B licence application runs in parallel |
| **MWK depreciation** | Transparent currency risk communication in diaspora features |
| **Mobile money API downtime** | Multi-provider integration (Airtel + TNM) |
| **Low financial literacy** | Education-first approach; Chichewa content; simulated trading |

---

## Contributing

Private venture. Contributions by invitation only. Enquiries: **oswald@cryptosi.org**

---

## Licence

Proprietary — All rights reserved.

---

*Built by the Crypto SI team. AfriTrade Malawi is a product of Webara Studio.*
