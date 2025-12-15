  # FVMMS Backend - Fishing Vessel Monitoring and Management System

[![Node.js](https://img.shields.io/badge/Node.js-18+-339933?logo=node.js&logoColor=white)](https://nodejs.org/)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.0+-3178C6?logo=typescript&logoColor=white)](https://www.typescriptlang.org/)
[![Express](https://img.shields.io/badge/Express-4.x-000000?logo=express&logoColor=white)](https://expressjs.com/)
[![Prisma](https://img.shields.io/badge/Prisma-5.x-2D3748?logo=prisma&logoColor=white)](https://www.prisma.io/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15+-336791?logo=postgresql&logoColor=white)](https://www.postgresql.org/)

**Hệ thống Giám sát và Quản lý Tàu cá** - Backend API phục vụ quản lý tàu cá, giám sát VMS, tuân thủ ranh giới biển, và báo cáo tuân thủ.

---

## 📋 Table of Contents

- [Features](#-features)
- [Tech Stack](#-tech-stack)
- [Prerequisites](#-prerequisites)
- [Installation](#-installation)
- [Configuration](#-configuration)
- [Database Setup](#-database-setup)
- [Running the Application](#-running-the-application)
- [API Documentation](#-api-documentation)
- [Project Structure](#-project-structure)
- [Development](#-development)
- [Testing](#-testing)
- [Deployment](#-deployment)

---

## ✨ Features

- 🔐 **Authentication & Authorization** - JWT-based authentication với role-based access control
- 🚢 **Vessel Management** - Quản lý tàu cá, giấy chứng nhận, thiết bị VMS
- 👥 **Crew Management** - Quản lý thuyền viên, chứng chỉ, phân công
- 🗺️ **Trip Management** - Lập kế hoạch chuyến đi, theo dõi, nhật ký đánh bắt
- 🌍 **VMS Tracking** - Giám sát vị trí tàu thời gian thực (GPS + PostGIS)
- 🚨 **Boundary Compliance** - Phát hiện vi phạm ranh giới, cảnh báo tự động
- 📊 **Compliance Reports** - Báo cáo tuân thủ, thống kê
- 🌦️ **Weather Integration** - Dữ liệu thời tiết, theo dõi bão
- 🔔 **Alerts & Notifications** - Cảnh báo thời gian thực, push notifications
- 📱 **Offline Sync** - Hỗ trợ offline-first cho mobile app

---

## 🛠 Tech Stack

- **Runtime**: Node.js 18+
- **Language**: TypeScript 5.0+
- **Framework**: Express.js 4.x
- **Database**: PostgreSQL 15+ với PostGIS extension
- **ORM**: Prisma 5.x
- **Authentication**: JWT (jsonwebtoken)
- **Validation**: Zod
- **Password Hashing**: bcrypt
- **API Documentation**: Swagger/OpenAPI

---

## 📦 Prerequisites

Đảm bảo môi trường đã cài đặt:

- **Node.js** >= 18.0.0 ([Download](https://nodejs.org/))
- **npm** hoặc **yarn**
- **PostgreSQL** >= 15.0 ([Download](https://www.postgresql.org/download/))
- **PostGIS** extension cho PostgreSQL ([Guide](https://postgis.net/install/))

**Kiểm tra version:**
```bash
node -v    # >= v18.0.0
npm -v     # >= 9.0.0
psql --version  # >= 15.0
```

---

## 🚀 Installation

### 1. Clone Repository
```bash
git clone <repository-url>
cd backend
```

### 2. Install Dependencies
```bash
npm install
# hoặc
yarn install
```

### 3. Install PostGIS (nếu chưa có)

**Windows:**
```bash
# Khi cài PostgreSQL, chọn "Stack Builder" và cài PostGIS bundle
```

**Linux (Ubuntu/Debian):**
```bash
sudo apt-get install postgresql-15-postgis-3
```

**macOS:**
```bash
brew install postgis
```

---

## ⚙️ Configuration

### 1. Tạo file `.env`

Copy file `.env.example` thành `.env`:
```bash
cp .env.example .env
```

### 2. Cấu hình `.env`

Chỉnh sửa file `.env` với thông tin database của bạn:

```env
# Database
DATABASE_URL="postgresql://username:password@localhost:5432/fvmms_db?schema=public"
SHADOW_DATABASE_URL="postgresql://username:password@localhost:5432/fvmms_shadow?schema=public"

# JWT
JWT_SECRET="your-super-secret-jwt-key-change-this-in-production"
JWT_EXPIRES_IN="1h"
REFRESH_TOKEN_SECRET="your-refresh-token-secret"
REFRESH_TOKEN_EXPIRES_IN="7d"

# Server
PORT=3000
NODE_ENV="development"

# CORS
CORS_ORIGIN="http://localhost:3000,http://localhost:4000"
```

**⚠️ QUAN TRỌNG:**
- Thay `username` và `password` bằng thông tin PostgreSQL của bạn
- Thay `JWT_SECRET` bằng một chuỗi bảo mật mạnh (production)
- Port mặc định PostgreSQL: **5432**

---

## 🗄️ Database Setup

### 1. Tạo Database

Mở PostgreSQL shell:
```bash
psql -U postgres
```

Tạo database:
```sql
CREATE DATABASE fvmms_db;
CREATE DATABASE fvmms_shadow;  -- Cho Prisma migrations

-- Kết nối vào database
\c fvmms_db

-- Enable PostGIS extension
CREATE EXTENSION IF NOT EXISTS postgis;

-- Kiểm tra PostGIS đã cài đặt
SELECT PostGIS_Version();
```

### 2. Chạy Prisma Migrations

Generate Prisma Client:
```bash
npx prisma generate
```

Chạy migrations để tạo schema:
```bash
npx prisma migrate dev --name init
```

### 3. Seed Database (Optional)

Nếu có seed data:
```bash
npx prisma db seed
```

### 4. Xem Database với Prisma Studio

```bash
npx prisma studio
```

Mở browser tại `http://localhost:5555` để xem database.

---

## 🏃 Running the Application

### Development Mode

**Với TypeScript watch mode:**
```bash
npm run dev
# hoặc
yarn dev
```

Server sẽ chạy tại `http://localhost:3000`

### Production Mode

**Build TypeScript:**
```bash
npm run build
```

**Start production server:**
```bash
npm start
```

### Verify Server Running

Test health endpoint:
```bash
curl http://localhost:3000/api/health
```

Hoặc mở browser: `http://localhost:3000`

---

## 📖 API Documentation

### Swagger UI

Sau khi start server, truy cập Swagger docs tại:
```
http://localhost:3000/api-docs
```

### Postman Collection

Import file `postman_collection.json` (nếu có) vào Postman để test API.

### Key Endpoints

#### Authentication
- `POST /api/auth/register` - Đăng ký
- `POST /api/auth/login` - Đăng nhập
- `POST /api/auth/refresh` - Refresh token
- `GET /api/auth/me` - Get current user

#### Vessels
- `GET /api/vessels` - Lấy danh sách tàu
- `POST /api/vessels` - Tạo tàu mới
- `GET /api/vessels/:id` - Chi tiết tàu
- `PUT /api/vessels/:id` - Cập nhật tàu
- `DELETE /api/vessels/:id` - Xóa tàu (soft delete)

#### Users
- `GET /api/users/profile` - Lấy profile
- `PUT /api/users/profile` - Cập nhật profile
- `GET /api/users` - Danh sách users (admin)

---

## 📂 Project Structure

```
backend/
├── prisma/
│   └── schema.prisma       # Database schema (27 models)
├── src/
│   ├── api/                # API modules
│   │   ├── auth/          # Authentication
│   │   ├── user/          # User management
│   │   ├── vessels/       # Vessel management
│   │   ├── trips/         # Trip management
│   │   ├── crew/          # Crew management
│   │   └── reports/       # Reports
│   ├── core/              # Core infrastructure
│   │   ├── config/        # Configuration
│   │   ├── errors/        # Error handling
│   │   ├── middlewares/   # Middlewares
│   │   ├── services/      # Shared services
│   │   └── utils/         # Utilities
│   ├── app.ts             # Express setup
│   └── swagger.ts         # API docs config
├── .env                   # Environment variables
├── .env.example           # Example env file
├── package.json
├── tsconfig.json
├── AI_CONTEXT.md          # 📖 Architecture & conventions (READ THIS!)
├── TODO.md                # 📋 Daily task tracking
└── README.md              # 👈 You are here
```

**📖 Đọc thêm về architecture:** Xem [`AI_CONTEXT.md`](./AI_CONTEXT.md) để hiểu kiến trúc, tech stack, và conventions.

---

## 👨‍💻 Development

### Code Style

- **Language**: TypeScript
- **Code naming**: Tiếng Anh
- **User messages**: Tiếng Việt
- **Linting**: ESLint + Prettier (nếu có)

### Architecture

**Layered Architecture:**
```
Controller → Service → Repository → Database
```

**File naming:**
- `*.controller.ts` - HTTP handlers
- `*.service.ts` - Business logic
- `*.repository.ts` - Database queries
- `*.route.ts` - Route definitions
- `*.validation.ts` - Input validation (Zod)

### Database Migrations

Tạo migration mới:
```bash
npx prisma migrate dev --name <migration-name>
```

Reset database (⚠️ XÓA TẤT CẢ DATA):
```bash
npx prisma migrate reset
```

### PostGIS Queries

Spatial queries dùng raw SQL:
```typescript
const results = await prisma.$queryRaw`
  SELECT * FROM fishing_logs 
  WHERE ST_Contains(
    ST_GeomFromText(${zoneGeom}, 4326),
    ST_GeomFromText(geom, 4326)
  )
`;
```

---

## 🧪 Testing

### Run Tests
```bash
npm test
```

### Run Tests with Coverage
```bash
npm run test:coverage
```

---

## 🚀 Deployment

### Using Docker (Recommended)

**Build image:**
```bash
docker build -t fvmms-backend .
```

**Run container:**
```bash
docker run -p 3000:3000 --env-file .env fvmms-backend
```

### Using Docker Compose

```bash
docker-compose up -d
```

### Manual Deployment

1. Set environment variables trên server
2. Run `npm run build`
3. Run `npm start`
4. Setup reverse proxy (Nginx)
5. Enable SSL (Let's Encrypt)

---

## 📞 Support

- **Email**: nguyenndinhquy@example.com
- **Issues**: [GitHub Issues](repository-url/issues)

---

## 📄 License

Copyright © 2025 FVMMS Team

---

**Happy Coding! 🚢⚓**
