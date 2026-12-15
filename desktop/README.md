# FVMMS Desktop

Cross-platform desktop client for **Nautilus / FVMMS**, a fishing vessel monitoring and management system.
It is the workspace for authorities, administrators and fleet owners, and it talks to the
[FVMMS backend](../backend/) over its REST API.

Part of the [Nautilus monorepo](../README.md).

**Stack:** .NET 9 · Avalonia UI 11 · ReactiveUI · CommunityToolkit.Mvvm · MediatR · Mapsui + NetTopologySuite · LiveCharts · Polly

## Features

- Sign in with JWT, role-aware navigation, profile and settings screens
- Vessel management
- Live monitoring map built with Mapsui
- Trip management: review, approve or reject planned trips
- Reports and statistics with charts
- System administration: users and master data

## Getting started

Requirements: the [.NET 9 SDK](https://dotnet.microsoft.com/download) and a running
[FVMMS backend](../backend/README.md#quick-start).

```bash
dotnet restore QuanLyTauCa.sln
dotnet run --project src/Presentation/QuanLyTauCa.Desktop.UI
```

The API address is read from
[`src/Presentation/QuanLyTauCa.Desktop.UI/appsettings.json`](src/Presentation/QuanLyTauCa.Desktop.UI/appsettings.json)
(`ApiBaseUrl`, default `http://localhost:3000`). With the backend's demo seed loaded, you can sign in with
the accounts listed in the backend's `prisma/SEED_README.md`.

## Architecture

Clean Architecture, split into four projects:

```
src/
  Core/QuanLyTauCa.Domain                  entities and domain rules
  Core/QuanLyTauCa.Application             use cases (MediatR), DTOs and interfaces
  Infrastructure/QuanLyTauCa.Infrastructure  HTTP API clients, logging and resilience (Polly)
  Presentation/QuanLyTauCa.Desktop.UI      Avalonia views and view models, grouped by feature
```
