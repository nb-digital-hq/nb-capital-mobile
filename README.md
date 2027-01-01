# NB Capital Mobile

<p align="center">
  <img src="docs/assets/branding/NB_Capital_Mobile.svg" alt="NB Capital Mobile" width="112" height="112">
</p>

<p align="center">
  <strong>Your money on your phone: what you have, what you owe and what comes next. And nowhere else.</strong>
</p>

<p align="center">
  <a href="LICENSE"><img alt="License: Apache 2.0" src="https://img.shields.io/badge/license-Apache%202.0-blue.svg"></a>
  <img alt="Version 1.0" src="https://img.shields.io/badge/version-1.0-informational.svg">
  <img alt="Platforms: Android, iOS (untested)" src="https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20(untested)-lightgrey.svg">
  <img alt="Built with Flutter" src="https://img.shields.io/badge/Flutter-Drift%20%2B%20Riverpod-02569B.svg">
  <img alt="Zero telemetry" src="https://img.shields.io/badge/telemetry-none-success.svg">
</p>

<p align="center">
  <strong>English</strong> · <a href="README.es.md">Español</a>
</p>

---

## TL;DR

NB Capital Mobile is a free, open-source personal finance app. It does what NB Capital does on the desktop, built for
the moment you spend: one tap on **+**, the amount, the category, done. Accounts, envelopes, goals, debts, credit
cards, subscriptions, investments, shared expenses and **the Notebook**, for people who lend or sell on instalments.
Everything stays on your phone: no account, no cloud, no telemetry. It never asks for your bank password and cannot
move money. It is part of the NB Digital community suite, under the Apache 2.0 licence.

## Features

| Area | What you get |
|---|---|
| **Today** | Net worth, how the month is going, emergency cushion and what is due next |
| **+** | An expense in seconds, transfers, instalments, electronic invoices from their QR code, photo or PDF |
| **Transactions** | Search and filters, several at a time, and bank statements in CSV, OFX or PDF, reviewed before saving |
| **The Notebook** | Clients, loans and sales on instalments, what is overdue, and receipts as an image, PDF or text |
| **Accounts and cards** | Balances in several currencies, closing and payment dates, the best day to buy, instalments or cash, term deposits |
| **Envelopes and goals** | Split your money without moving it, payday rules, savings goals and a traffic light for wishes |
| **Debts** | Snowball or avalanche, and what an extra payment saves |
| **Subscriptions and groceries** | Upcoming charges, repeated charges found for you and prices per shop |
| **Investments, groups and lab** | Portfolio, property and rent, shared expenses, calculators and exchange rates |
| **Your future** | A line with what you will have, and what changes if you buy, switch jobs or pay a debt early |
| **The river and month close** | Where the year went, and six short steps to leave each month in order |
| **The Counter** | Catalog, sales, credit, stock, the daily till and receipts with your name |
| **Your computer** | Optional sync with NB Capital for desktop over your local network, encrypted, with nothing in between |
| **Personalisation** | The 100 themes of the NB Digital suite, three design languages, app icons, reminders and home screen widgets (Android) |
| **Languages** | English, Spanish and Portuguese |

## Privacy guarantees

Enforced by code and automated checks; the full statement is in [PRIVACY.md](PRIVACY.md).

* **Zero telemetry and zero logs.** No analytics, no crash reporting, no log files.
* **One network exit.** Exchange rates and investment prices, only when you ask, sending the currency or symbol and
  never how much you have; GitHub, only when you tap "Check for updates"; and your own computer, only after you link
  it. Any other client fails the checks.
* **Discreet by default.** Reminders and widgets show no amounts or names until you choose so.
* **Not financial advice.** Calculations are based on what you write down.

## Architecture at a glance

```mermaid
flowchart LR
  UI["Interface<br/>Flutter"] --> DO["Money rules<br/>core/dominio"]
  DO --> DB[("Drift / SQLite<br/>everything you log")]
  UI --> NAT["Android bridges<br/>reminders, widgets"]
  DB <--> SY["Sync engine"]
  SY --> NET{{"lib/core/network<br/>single network exit"}}
  NET -. "local network" .-> PC(("Your computer"))
  NET -. "only on request" .-> PR(("Rates and prices"))
  NET -. "only on request" .-> GH(("GitHub releases"))
```

More detail in [docs/architecture](docs/architecture/README.md) (Spanish).

## Screenshots and video

[![A tour of NB Capital Mobile](docs/assets/screenshots/demo-poster.webp)](docs/assets/video/nb-capital-mobile-demo.mp4)

*A short tour of the real app with a fictional profile ([MP4](docs/assets/video/nb-capital-mobile-demo.mp4)).*

| Today | Your future | The money river |
|---|---|---|
| ![Today](docs/assets/screenshots/today.webp) | ![Your future](docs/assets/screenshots/future.webp) | ![The money river](docs/assets/screenshots/river.webp) |

| Month close | The Counter | Sales and margins |
|---|---|---|
| ![Month close](docs/assets/screenshots/close.webp) | ![The Counter](docs/assets/screenshots/counter.webp) | ![Sales and margins](docs/assets/screenshots/sales.webp) |

| Add an expense | Transactions | The Notebook |
|---|---|---|
| ![Add an expense](docs/assets/screenshots/add.webp) | ![Transactions](docs/assets/screenshots/transactions.webp) | ![The Notebook](docs/assets/screenshots/notebook.webp) |

| Envelopes | Goals | Debts |
|---|---|---|
| ![Envelopes](docs/assets/screenshots/envelopes.webp) | ![Goals](docs/assets/screenshots/goals.webp) | ![Debts](docs/assets/screenshots/debts.webp) |

| Credit cards | Your year | Paper theme |
|---|---|---|
| ![Credit cards](docs/assets/screenshots/cards.webp) | ![Your year](docs/assets/screenshots/year.webp) | ![Paper theme](docs/assets/screenshots/paper.webp) |

The names and amounts in these images were generated for the demonstration; they belong to no one.

## Quick install

Download from the release page and verify against `SHA256SUMS` and its Ed25519 signature `SHA256SUMS.sig` (see
[supply chain](docs/audit/supply-chain.md)).

| Device | Package |
|---|---|
| Most Android phones (64-bit) | `NB-Capital-Mobile-1.1.0-arm64-v8a.apk` |
| Older 32-bit Android phones | `NB-Capital-Mobile-1.1.0-armeabi-v7a.apk` |
| Android emulators, Intel/AMD Chromebooks | `NB-Capital-Mobile-1.1.0-x86_64.apk` |
| Any Android device | `NB-Capital-Mobile-1.1.0-universal.apk` |
| iPhone and iPad | `NB-Capital-Mobile-1.1.0-ios-unsigned.ipa` (**untested**) |

Android 8.0 or later is the verified platform. Because the app does not come from a store, Android warns before
installing it. The iOS build is published **untested on a real device** and without an Apple signature: you need to
sign it yourself. Reminders, widgets, the per-theme icon, the NB Hub bridge and the in-app updater are Android-only.

To build from source:

```bash
just setup                                   # dependencies, Drift code and texts
flutter run --dart-define=NB_DEMO=true       # run with the fictional demo profile
just apk
```

Details: [developer setup](docs/developer/setup.md).

## Documentation

| If you want to... | Read |
|---|---|
| Use the application | [User guide](docs/user/README.md) |
| Evaluate it for an institution | [Institution](docs/institution/README.md) |
| Understand how it is built | [Architecture](docs/architecture/README.md) |
| Know why it is built this way | [ADR](docs/adr/README.md) |
| Contribute | [CONTRIBUTING.md](CONTRIBUTING.md) and [developer guide](docs/developer/README.md) |
| Work on it with an AI agent | [AGENTS.md](AGENTS.md) |

## Contributing, security and conduct

Contributions are welcome under the Developer Certificate of Origin (`git commit -s`); see
[CONTRIBUTING.md](CONTRIBUTING.md). Report vulnerabilities privately as described in [SECURITY.md](SECURITY.md).
Participation is governed by the [Code of Conduct](CODE_OF_CONDUCT.md).

## Licence and trademarks

Apache License 2.0; see [LICENSE](LICENSE) and [NOTICE](NOTICE). The names "NB", "NB Digital", "NB Capital" and
"NB Capital Mobile" and their logos are not licensed under Apache 2.0; see [TRADEMARKS.md](TRADEMARKS.md). To cite
the project, use [CITATION.cff](CITATION.cff).
