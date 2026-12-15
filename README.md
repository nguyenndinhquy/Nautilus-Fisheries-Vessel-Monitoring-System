# 🌊 Nautilus: Fisheries Vessel Monitoring System

A fishing vessel monitoring and management system (FVMMS) for Vietnamese fisheries. Authorities follow vessels and
trips, check fishing zones and IUU compliance, while captains plan trips and keep an electronic fishing logbook from
their phone.

[![Backend](https://github.com/nguyenndinhquy/Nautilus-Fisheries-Vessel-Monitoring-System/actions/workflows/backend.yml/badge.svg)](https://github.com/nguyenndinhquy/Nautilus-Fisheries-Vessel-Monitoring-System/actions/workflows/backend.yml)
[![Desktop](https://github.com/nguyenndinhquy/Nautilus-Fisheries-Vessel-Monitoring-System/actions/workflows/desktop.yml/badge.svg)](https://github.com/nguyenndinhquy/Nautilus-Fisheries-Vessel-Monitoring-System/actions/workflows/desktop.yml)
[![Mobile](https://github.com/nguyenndinhquy/Nautilus-Fisheries-Vessel-Monitoring-System/actions/workflows/mobile.yml/badge.svg)](https://github.com/nguyenndinhquy/Nautilus-Fisheries-Vessel-Monitoring-System/actions/workflows/mobile.yml)

📖 **Read more:** [Project write-up](https://nguyenndinhquy.github.io/Blog/projects/nautilus/) ·
[PostGIS schema for vessel telemetry](https://nguyenndinhquy.github.io/Blog/projects/fvmms-schema/)

## 🧩 Modules

All three apps live in this repository:

| Folder | Who uses it | What it does | Stack |
| :-- | :-- | :-- | :-- |
| ⚙️ [`backend/`](backend/) | Desktop and mobile apps | REST API with auth and roles, vessels, crew, trips, fishing logs, geofences, violations, alerts, reports and offline sync | Node.js, Express, TypeScript, Prisma, PostgreSQL + PostGIS, Swagger |
| 🖥 [`desktop/`](desktop/) | Authorities and fleet owners | Monitoring dashboard and map, trip approval, reports, administration | .NET 9, Avalonia UI, MediatR, Mapsui |
| 📱 [`mobile/`](mobile/) | Captains and fishermen | Trip planning, fishing logbook, vessel and crew records, map and weather, notifications | Flutter, Bloc/Cubit, Dio, sqflite |

## 🏗 Architecture

```mermaid
graph LR
    M[📱 Mobile<br/>Flutter] -->|REST + JWT| B[⚙️ Backend<br/>Express + Prisma]
    D[🖥 Desktop<br/>Avalonia] -->|REST + JWT| B
    B <--> P[(PostgreSQL<br/>+ PostGIS)]
```

**How a trip flows**

1. A captain plans a trip on the phone: vessel, crew and fishing zone.
2. The authority reviews it on the desktop and approves or rejects it.
3. During the trip the crew records catches in the logbook. The app works offline and syncs when back in coverage.
4. Vessel positions are checked against geofence zones. Boundary crossings become violations and alerts, which feed
   the compliance reports.

## 🔍 Highlights

- **Data model:** 26 tables covering vessels, certificates, crew, trips, catches, VMS positions, geofence zones,
  violations, weather and storm tracking, approvals, notifications, offline queue and audit log.
- **Geospatial:** positions and zones are stored as PostGIS geometries (SRID 4326) and checked with spatial queries.
- **Five roles:** `admin`, `government`, `fleet_owner`, `captain`, `fisherman`, enforced by JWT middleware.
- **Offline first on mobile:** a local SQLite queue records changes at sea and replays them through a sync endpoint.
- **Clean layering on desktop:** Clean Architecture with MediatR commands and queries behind an Avalonia MVVM UI.

## 🚀 Run it locally

1. **Backend** (Node.js 20, Docker): start PostgreSQL + PostGIS, load the demo data and run the API on port 3000.

   ```bash
   cd backend
   cp .env.example .env
   docker compose up -d
   npm install && npm run db:push && npm run db:seed
   npm run dev
   ```

   API docs are served by Swagger; see [backend/README.md](backend/README.md#quick-start). The seed creates one demo
   account per role, listed in [`backend/prisma/SEED_README.md`](backend/prisma/SEED_README.md).
2. **Desktop** (.NET 9 SDK): `cd desktop && dotnet run --project src/Presentation/QuanLyTauCa.Desktop.UI`
   ([details](desktop/README.md)).
3. **Mobile** (Flutter): `cd mobile && flutter run` on an Android emulator, or add
   `--dart-define=API_URL=http://<your-pc-ip>:3000` for a real phone ([details](mobile/README.md)).

## 👥 Team

Built in 2025 by [Đình Quý](https://github.com/nguyenndinhquy) (backend, database, mobile and desktop), with
[TruongHieuHuy](https://github.com/TruongHieuHuy) contributing to the desktop app.

---

Vietnam Fisheries Vessel Monitoring Project, 2025
