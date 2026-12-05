# Backend Service — Price Tracker API

Node.js + Express 5 + Microsoft SQL Server backend powering product scraping, scheduled price checks, authentication, and push notifications.

## Architecture

The service follows a layered **Routes -> Controllers -> Services / Repositories -> MSSQL** architecture:

- `server.js`: Express bootstrap, `/health` endpoint, route mounting, error handling, and graceful shutdown.
- `src/config/`:
  - `env.js`: Centralized environment loading and validation.
  - `db.js`: Singleton MSSQL connection pool (`connectDB`, `closeDB`).
- `src/routes/`: Endpoint definitions for `/api/auth`, `/api/products`, and `/api/notifications`.
- `src/controllers/`: HTTP validation and response mapping (`authController`, `productController`, `notificationController`).
- `src/repositories/`: Parameterized SQL queries and stored procedure calls (`userRepository`, `productRepository`, `notificationRepository`).
- `src/services/`:
  - `scraperService.js` + `scraper/`: `ConfigService` (DB-backed selectors), `BrowserManager` (Puppeteer stealth pool), and `ScraperEngine` (JSON-LD + DOM scoring extraction).
  - `notificationService.js`: Firebase Admin SDK multicast FCM dispatcher.
- `src/jobs/priceCheckJob.js`: Scheduled `node-cron` price checker.
- `src/middleware/authMiddleware.js`: JWT Bearer verification.
- `src/utils/`: Winston logger (`logger.js`) and SMTP/Ethereal mailer (`emailService.js`).
- `database/migrations/`: SQL schema, stored procedures (`sp_UpdateProductPrice`), and marketplace selector seeds.
- `scripts/`: Migration runner scripts (`run_migrate_v5.js`, `run_migrate_v6.js`, `run_migrate_v7.js`) and scraper verification utility (`verify_fixes.js`).
- `tests/`: Unit tests using Node's built-in `node:test` runner.

## Quick Start

```bash
cp .env.example .env
npm install
npm test
npm start
```
