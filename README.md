# 🌊 Nautilus: Fisheries Vessel Monitoring System

A fishing vessel monitoring and management system (FVMMS) for Vietnamese fisheries. Authorities follow vessels and
trips, check fishing zones and IUU compliance, while captains plan trips and keep an electronic fishing logbook from
their phone.

> **This is a showcase page.** The source code (backend, desktop and mobile) is kept in private repositories.
> The write-ups below explain the design, and the code is available on request.

📖 **Read more:** [Project write-up](https://nguyenndinhquy.github.io/Blog/projects/nautilus/) ·
[PostGIS schema for vessel telemetry](https://nguyenndinhquy.github.io/Blog/projects/fvmms-schema/)

## 🧩 Modules

| Module | Who uses it | What it does | Stack |
| :-- | :-- | :-- | :-- |
| ⚙️ **Backend** | Desktop and mobile apps | REST API with auth and roles, vessels, crew, trips, fishing logs, geofences, violations, alerts, reports and offline sync | Node.js, Express, TypeScript, Prisma, PostgreSQL + PostGIS, Swagger |
| 🖥 **Desktop** | Authorities and fleet owners | Monitoring dashboard and map, trip approval, reports, administration | .NET 9, Avalonia UI, MediatR, Mapsui |
| 📱 **Mobile** | Captains and fishermen | Trip planning, fishing logbook, vessel and crew records, map and weather, notifications | Flutter, Bloc/Cubit, Dio, sqflite |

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

## 👥 Team

Built in 2025 by [Đình Quý](https://github.com/nguyenndinhquy) (backend, database, mobile and desktop), with
[TruongHieuHuy](https://github.com/TruongHieuHuy) contributing to the desktop app.

---

Vietnam Fisheries Vessel Monitoring Project, 2025
