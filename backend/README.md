# FVMMS Backend

REST and WebSocket API for **Nautilus / FVMMS**, a fishing vessel monitoring and management system.
It serves the [desktop app](https://github.com/nguyenndinhquy/fvmms-desktop) used by authorities and fleet owners,
and the [mobile app](https://github.com/nguyenndinhquy/fvmms-mobile) used by captains and fishermen.

Project hub: [Nautilus-Fisheries-Vessel-Monitoring-System](https://github.com/nguyenndinhquy/Nautilus-Fisheries-Vessel-Monitoring-System)

**Stack:** Node.js · Express · TypeScript · Prisma · PostgreSQL + PostGIS · JWT · Zod · Socket.IO · Swagger

## Features

- JWT authentication with refresh tokens and role-based access: `admin`, `government`, `fleet_owner`, `captain`, `fisherman`
- Vessels, certificates, crew and captain assignments
- Trip planning with an approval and rejection flow
- Electronic fishing logs with species master data
- Geofence zones, boundary violation detection and compliance reports
- Offline sync endpoint for the mobile client, plus real-time alerts over Socket.IO
- Swagger UI at `/api-docs`

The database schema has 26 models; see [`prisma/schema.prisma`](prisma/schema.prisma).

## Quick start

Requirements: Node.js 20+, and Docker (or your own PostgreSQL 15+ with PostGIS).

```bash
npm install
cp .env.example .env          # then set JWT_SECRET and JWT_REFRESH_SECRET
docker compose up -d          # PostgreSQL + PostGIS on localhost:5432
npm run db:push               # create the tables from the Prisma schema
npm run db:seed               # optional: demo users, vessels, species and trips
npm run dev
```

The API listens on `http://localhost:3000`, the port the desktop and mobile clients expect.
Swagger UI is at `http://localhost:3000/api-docs`.

Seeded demo accounts are listed in [`prisma/SEED_README.md`](prisma/SEED_README.md).

## Configuration

| Variable | Required | Description |
| --- | --- | --- |
| `DATABASE_URL` | yes | PostgreSQL connection string |
| `JWT_SECRET` | yes | At least 32 characters |
| `JWT_REFRESH_SECRET` | yes | At least 32 characters, different from `JWT_SECRET` |
| `PORT` | no | Defaults to `4000` in code; `.env.example` sets `3000` for the clients |
| `SHADOW_DATABASE_URL` | no | Only for `prisma migrate dev` |

## Scripts

| Script | Description |
| --- | --- |
| `npm run dev` | Start with nodemon and ts-node |
| `npm run build` / `npm start` | Compile to `dist/` and run the build |
| `npm run typecheck` | Type-check without emitting |
| `npm run db:push` / `npm run db:seed` | Sync the schema and load demo data |
| `npm run format` | Format with Prettier |

## Project structure

```
src/
  api/          feature modules (auth, vessels, trips, crew, geofence, violations, sync, reports, ...)
                each with route, controller, service/repository and Zod validation
  core/         config, errors, middlewares (auth, rate limiting, errors), services and utilities
  middleware/   file upload handling
  swagger.ts    OpenAPI definition
prisma/         schema, migrations and seed script
```
