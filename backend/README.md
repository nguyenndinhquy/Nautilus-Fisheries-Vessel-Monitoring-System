# FVMMS Backend

REST API for the Fishing Vessel Monitoring and Management System (FVMMS), serving the
desktop (WPF) and mobile (Flutter) clients.

**Stack:** Node.js, Express, TypeScript, Prisma, PostgreSQL (PostGIS), JWT, Zod, Swagger.

## Prerequisites

- Node.js 20 or later
- PostgreSQL 14 or later with the PostGIS extension available

## Getting started

1. Install dependencies:

   ```bash
   npm install
   ```

2. Create the environment file and fill in real values:

   ```bash
   cp .env.example .env
   ```

   | Variable              | Description                                              |
   | --------------------- | -------------------------------------------------------- |
   | `DATABASE_URL`        | PostgreSQL connection string                             |
   | `SHADOW_DATABASE_URL` | Disposable database used by `prisma migrate dev`         |
   | `JWT_SECRET`          | Secret used to sign JWTs; use a long random value        |
   | `PORT`                | HTTP port (default `4000`)                               |

3. Apply database migrations and generate the Prisma client:

   ```bash
   npx prisma migrate dev
   ```

   In production or CI, use `npx prisma migrate deploy` instead.

4. Start the development server:

   ```bash
   npm run dev
   ```

The API is served at `http://localhost:4000` and the Swagger UI at
`http://localhost:4000/api-docs`.

## Scripts

| Script          | Description                                |
| --------------- | ------------------------------------------ |
| `npm run dev`   | Run with `nodemon` + `ts-node`             |
| `npm run build` | Compile TypeScript to `dist/`              |
| `npm start`     | Run the compiled build (`dist/app.js`)     |
| `npm run format`| Format sources with Prettier               |

## Project structure

```
prisma/        Prisma schema and migrations
src/api/       Feature modules (routes, controllers, services, validation)
src/core/      Config, middlewares, utilities
src/app.ts     Application entry point
```

## License

ISC
