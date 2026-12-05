# Price Tracker — Full-Stack E-Commerce Price Monitoring System

[![CI](https://github.com/LokmanBeyaz/Tracking_app/actions/workflows/ci.yml/badge.svg)](https://github.com/LokmanBeyaz/Tracking_app/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

A full-stack price tracking platform consisting of a **Node.js + Express + MSSQL** backend with a database-driven **Puppeteer/Cheerio scraping engine** and a **Flutter (Riverpod + GoRouter)** cross-platform mobile client.

Users paste product URLs from supported e-commerce marketplaces, set a target price, view historical price charts, and receive push/local notifications when prices drop or items return to stock.

---

## System Architecture

```mermaid
flowchart LR
    Mobile["Flutter App\n(Riverpod · GoRouter · Dio · FL Chart)"]
    API["Express REST API\n(JWT · bcrypt · Winston)"]
    Repo["Repository Layer\n(User · Product · Notification)"]
    DB[("MSSQL Server\n(Tables · SiteConfigs · Stored Procedures)")]
    Cron["Cron Scheduler\n(node-cron)"]
    Scraper["Dynamic Scraper Engine\n(Puppeteer Stealth · Cheerio)"]
    FCM["Firebase Cloud Messaging\n& SMTP / Ethereal"]

    Mobile <-->|HTTPS / JSON + Bearer JWT| API
    API --> Repo
    Repo <--> DB
    API --> Scraper
    Cron --> Scraper
    Cron --> Repo
    Scraper <-->|Selectors from SiteConfigs| DB
    Cron --> FCM
    FCM -.->|Price Drop / Stock Alerts| Mobile
```

---

## Key Features

### Backend (`backend/`)
- **Dynamic Database-Driven Scraper:** Marketplace CSS/JSON-LD selectors, blocked patterns, and content scoring rules are stored in MSSQL (`SiteConfigs`) rather than hardcoded, enabling rapid addition of new retailers (Trendyol, Hepsiburada, Amazon TR, N11, PTTAVM, Teknosa, MediaMarkt, etc.).
- **Layered Architecture:** Strict separation across `routes/`, `controllers/`, `services/`, `repositories/`, `jobs/`, `middleware/`, and `config/`.
- **Automated Price Tracking:** Scheduled `node-cron` jobs scan tracked products in chunks, update prices via the `sp_UpdateProductPrice` stored procedure, record price history, and trigger FCM push alerts.
- **Authentication & Security:** `bcryptjs` password hashing, JWT authentication middleware, parameterized MSSQL queries, daily rate limits on password resets and profile updates, and validated reset tokens.
- **Observability:** Structured JSON and console logging via `winston` plus `/health` endpoint and graceful shutdown.

### Mobile App (`mobile/`)
- **State & Navigation:** `flutter_riverpod` state management and `go_router` declarative routing with deep-link support for password reset callbacks.
- **Analytics & Price History:** Interactive charts with `fl_chart`, savings dashboard, priority sorting for recently changed products, and multi-image product gallery.
- **Localization & Theming:** Full Turkish (`tr`) and English (`en`) support via `easy_localization`, plus light and dark themes.
- **Notifications:** Firebase Cloud Messaging (FCM), `flutter_local_notifications`, and `workmanager` background sync.

---

## Tech Stack

| Layer | Technologies |
| --- | --- |
| **Mobile** | Flutter, Dart, Riverpod, GoRouter, Dio, FL Chart, Easy Localization, SharedPreferences, FCM |
| **Backend** | Node.js, Express 5, MSSQL (`mssql`), Puppeteer Extra (Stealth), Cheerio, Node-Cron, Winston |
| **Auth & Messaging** | JWT (`jsonwebtoken`), `bcryptjs`, Nodemailer (SMTP / Ethereal), Firebase Admin SDK |
| **Database** | Microsoft SQL Server (Tables, Stored Procedures, Site Config Migrations) |

---

## Repository Structure

```text
Tracking_app/
├── backend/
│   ├── server.js                    # Express entrypoint, healthcheck, graceful shutdown
│   ├── .env.example                 # Environment variable template
│   ├── database/
│   │   └── migrations/              # MSSQL schema, stored procedures, and site config seeds
│   ├── scripts/                     # Migration runners and scraper verification scripts
│   ├── tests/                       # Node built-in unit tests (node:test)
│   └── src/
│       ├── config/                  # env.js (validated config), db.js (MSSQL pool)
│       ├── controllers/             # authController, productController, notificationController
│       ├── jobs/                    # Scheduled priceCheckJob (node-cron)
│       ├── middleware/              # JWT Bearer authMiddleware
│       ├── repositories/            # userRepository, productRepository, notificationRepository
│       ├── routes/                  # /api/auth, /api/products, /api/notifications
│       ├── services/                # scraperService, notificationService, scraper engine modules
│       └── utils/                   # winston logger, emailService
└── mobile/
    ├── lib/
    │   ├── core/                    # api_constants, app_router, app_theme, responsive helpers
    │   ├── models/                  # ProductModel, UserModel
    │   ├── providers/               # Riverpod state providers
    │   ├── screens/                 # Auth, Home, Product Detail, Analysis, Notifications, Profile
    │   ├── services/                # API clients, FCM, local notifications, Workmanager
    │   ├── utils/                   # Price parsing/formatting, dialogs, logger, toasts
    │   └── widgets/                 # Modular UI components
    ├── assets/                      # Translations (tr.json, en.json) and visual assets
    └── test/                        # Flutter unit tests
```

---

## Getting Started

### 1. Database Setup (MSSQL)
Run the SQL scripts in `backend/database/migrations/` against your MSSQL instance (starting with `restore_db_v2.sql` and `migrate_master.sql`, then `seed_site_configs.sql` / versioned migrations).

### 2. Backend Setup
```bash
cd backend
cp .env.example .env
# Fill in MSSQL credentials, JWT_SECRET, and optional SMTP / Firebase Admin settings
npm install
npm start
```

Available scripts:
```bash
npm run dev       # Start with file watching
npm test          # Run backend unit tests
```

### 3. Mobile Setup
```bash
cd mobile
flutter pub get

# Optional: configure Firebase for push notifications
# Copy android/app/google-services.json.example -> android/app/google-services.json
# or run: flutterfire configure

# Run pointing to your backend API (defaults to http://10.0.2.2:3000/api for Android Emulator)
flutter run --dart-define=API_BASE_URL=http://localhost:3000/api
```

---

## API Overview

| Method | Endpoint | Auth | Description |
| --- | --- | --- | --- |
| `GET` | `/health` | Public | Service health check |
| `POST` | `/api/auth/register` | Public | Register user (bcrypt hashed password) |
| `POST` | `/api/auth/login` | Public | Authenticate and issue JWT |
| `POST` | `/api/auth/forgot-password` | Public | Request password reset link (max 3/day) |
| `GET/POST` | `/api/auth/reset-password` | Public | Render and submit token-verified reset form |
| `PUT` | `/api/auth/profile` | JWT | Update full name or password (max 1/day) |
| `POST` | `/api/products/track` | JWT | Scrape product URL and start tracking |
| `GET` | `/api/products/my-list` | JWT | List user's tracked products |
| `GET` | `/api/products/:id` | JWT | Get tracked product detail |
| `GET` | `/api/products/:id/history` | JWT | Get historical price timeline |
| `PUT` | `/api/products/:id/target-price` | JWT | Update target price alert threshold |
| `DELETE` | `/api/products/:id` | JWT | Stop tracking (with orphan cleanup) |
| `PUT` | `/api/products/fcm-token` | JWT | Register device FCM token |
| `GET` | `/api/notifications` | JWT | List notifications |
| `PUT` | `/api/notifications/read-all` | JWT | Mark all notifications as read |
| `DELETE` | `/api/notifications/:id` | JWT | Delete a notification |

---

## Testing & Quality Checks

```bash
# Backend unit tests
cd backend && npm test

# Mobile static analysis & tests
cd mobile && flutter analyze && flutter test
```

## License

This project is available under the MIT License.
