# AI_CONTEXT.md - FVMMS Backend

**Fishing Vessel Monitoring and Management System (FVMMS)**  
*Hệ thống Giám sát và Quản lý Tàu cá*

---

## 📋 Phần 1: Tech Stack & Architecture (Bản đồ tư duy)

### 🎯 Mục tiêu dự án
**FVMMS (Fishing Vessel Monitoring and Management System)** là hệ thống quản lý tàu cá toàn diện, bao gồm:
- Quản lý tàu cá và thuyền viên (Vessel & Crew Management)
- Giám sát vị trí tàu thời gian thực (VMS - Vessel Monitoring System)
- Quản lý chuyến đi và nhật ký đánh bắt (Trip Planning & Fishing Logs)
- Tuân thủ ranh giới và cảnh báo vi phạm (Geofence & Boundary Compliance)
- Báo cáo tuân thủ và dữ liệu thời tiết (Compliance Reports & Weather Data)
- Quản lý tài liệu và phê duyệt (Document Workflow & Approvals)
- Thông báo và cảnh báo (Alerts & Notifications)

### 🛠 Tech Stack

#### Backend (Node.js)
- **Runtime**: Node.js với TypeScript
- **Framework**: Express.js
- **ORM**: Prisma (PostgreSQL + PostGIS)
- **Authentication**: JWT (Access Token + Refresh Token)
- **Validation**: Zod
- **Database**: PostgreSQL 5432 với PostGIS extension (spatial data)

#### Mobile App
- **Framework**: Flutter
- **Offline-first**: Hỗ trợ đồng bộ dữ liệu offline (OfflineQueue, SyncLog)

#### Data Processing (Python)
- **ETL Pipeline**: Python scripts cho xử lý dữ liệu batch
- **Geospatial**: PostGIS cho xử lý dữ liệu không gian

### 🏗 Architecture Pattern

**Layered Architecture (3-tier)**

```
┌─────────────────────────────────────┐
│       Controller Layer              │  ← HTTP request/response handling
│  - auth.controller.ts               │  ← Input validation (Zod)
│  - user.controller.ts               │  ← Route parameter extraction
│  - vessels/management.controller.ts │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│       Service Layer                 │  ← Business logic
│  - auth.service.ts                  │  ← Data transformation
│  - user.service.ts                  │  ← Complex operations
│  - vessels/management.service.ts    │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│      Repository Layer               │  ← Database operations
│  - auth.repository.ts               │  ← Prisma queries
│  - vessels/management.repository.ts │  ← Raw SQL (PostGIS)
└─────────────────────────────────────┘
```

**Directory Structure:**
```
src/
├── api/                    # API modules (domain-driven)
│   ├── auth/              # Authentication & Authorization
│   ├── user/              # User management
│   ├── vessels/           # Vessel management
│   │   ├── management/    # CRUD operations
│   │   ├── tracking/      # VMS data
│   │   ├── documents/     # Document management
│   │   ├── devices/       # VMS device management
│   │   └── common/        # Shared vessel utilities
│   ├── trips/             # Trip planning & monitoring
│   │   ├── planning/      # Trip CRUD
│   │   ├── monitoring/    # Trip tracking
│   │   └── fishing-logs/  # Catch logging
│   ├── crew/              # Crew management
│   │   ├── directory/     # Crew CRUD
│   │   └── assignments/   # Crew-trip assignments
│   └── reports/           # Compliance & analytics reports
├── core/                  # Core infrastructure
│   ├── config/            # Configuration (env, database)
│   ├── errors/            # Custom error classes
│   ├── middlewares/       # Express middlewares (auth, error)
│   ├── services/          # Shared services (JWT, email)
│   └── utils/             # Utilities (validation, helpers)
├── app.ts                 # Express app setup
└── swagger.ts             # API documentation
```

### 🔐 Authentication & Authorization
- **JWT-based**: Access Token (short-lived) + Refresh Token (long-lived)
- **User Roles**: 
  - `admin` - Quản trị viên hệ thống
  - `government` - Cơ quan quản lý nhà nước
  - `fleet_owner` - Chủ tàu
  - `fisherman` - Thuyền viên
  - `captain` - Thuyền trưởng

---

## 📊 Phần 2: Database Schema (Prisma)

### Core Entities (27 Models)

#### 1. **User Management**
- `User` - Người dùng hệ thống (username, email, role, passwordHash)

#### 2. **Vessel & Crew**
- `Vessel` - Tàu cá (vesselCode, vesselName, ownerId, status)
- `Certificate` - Giấy chứng nhận tàu
- `Crew` - Thuyền viên (fullName, citizenId, roleOnVessel)
- `CrewCertificate` - Chứng chỉ thuyền viên
- `CrewAssignment` - Phân công thuyền viên cho chuyến đi

#### 3. **Trip & Logging**
- `Trip` - Chuyến đi (tripCode, departurePort, tripStatus, approvalStatus)
- `FishingLog` - Nhật ký đánh bắt (catchWeightKg, speciesCode, geom)
- `Species` - Danh mục loài cá
- `VMSData` - Dữ liệu VMS (latitude, longitude, geom, speedKnots)

#### 4. **Geospatial & Compliance**
- `GeofenceZone` - Vùng ranh giới (zoneType: eez, territorial, restricted)
- `BoundaryViolation` - Vi phạm ranh giới
- `ComplianceReport` - Báo cáo tuân thủ

#### 5. **Document Workflow**
- `Document` - Tài liệu (fileUrl, documentType, status)
- `ApprovalRequest` - Yêu cầu phê duyệt

#### 6. **Alert & Notification**
- `Alert` - Cảnh báo (alertType: weather, storm, boundary_violation)
- `Notification` - Thông báo gửi đến người dùng
- `DeviceToken` - Token thiết bị (FCM/APNS)

#### 7. **Weather & External Data**
- `WeatherData` - Dữ liệu thời tiết
- `StormTracking` - Theo dõi bão

#### 8. **Offline Sync**
- `OfflineQueue` - Hàng đợi đồng bộ offline (operation: create/update/delete)
- `SyncLog` - Lịch sử đồng bộ

#### 9. **System Administration**
- `AuditLog` - Nhật ký kiểm toán (action, entityType, oldValue, newValue)
- `SystemSettings` - Cấu hình hệ thống
- `EventLog` - Nhật ký sự kiện hệ thống

### 🗄 Enums (18 Enums)
```typescript
UserRole, VesselStatus, CertificateStatus, TripStatus, 
ApprovalStatus, SyncStatus, DeviceStatus, ZoneType, 
ViolationType, Severity, AlertType, AlertSeverity, 
DocumentStatus, RequestPriority, RequestStatus, 
DeliveryStatus, Platform, Operation, QueueStatus, 
EventSeverity, ComplianceStatus
```

### 🌍 PostGIS Integration
**Spatial Data Fields (stored as WKT text):**
- `geom` in FishingLog, VMSData, WeatherData (Point)
- `geom` in GeofenceZone (Polygon)
- `geom` in StormTracking (Point), `forecastPath` (LineString)

**Usage:**
```sql
-- Store: ST_GeomFromText('POINT(lon lat)', 4326)
-- Retrieve: ST_AsText(geom)
-- Query với Prisma raw SQL:
prisma.$queryRaw`SELECT * FROM fishing_logs WHERE ST_Contains(...)`
```

---

## 🎨 Phần 3: Quy ước đặc biệt (Conventions)

### 📝 Naming Conventions
✅ **LUÔN dùng tiếng Anh** cho:
- Tên biến, hàm, class, file
- Code comments (inline)
- Database column names (snake_case mapping)

✅ **Dùng tiếng Việt** cho:
- User-facing messages (error messages, notifications)
- Response messages trong API
- Documentation nội bộ (nếu team yêu cầu)

**Examples:**
```typescript
// ✅ ĐÚNG
const vesselCode = req.body.vesselCode;
throw new AppError('Tàu với mã ${code} đã tồn tại', 409);

// ❌ SAI
const maTau = req.body.maTau;
throw new AppError('Vessel code already exists', 409);
```

### 🛡 Error Handling
**Centralized Error Handling:**
- Custom `AppError` class trong `core/errors/AppError.ts`
- Global error middleware bắt tất cả errors
- Controllers dùng `try-catch` và call `next(err)`

```typescript
// Service layer
if (!vessel) {
  throw new AppError('Không tìm thấy tàu', 404);
}

// Controller
export const getVessel = async (req, res, next) => {
  try {
    const vessel = await vesselService.getById(req.params.id);
    res.json({ status: 'success', data: vessel });
  } catch (err) {
    next(err); // ← Middleware xử lý
  }
};
```

### ✔️ Validation
- **Input validation**: Zod schemas trong `*.validation.ts`
- **Validate tại controller layer** (trước khi gọi service)
- **Re-export types** từ Zod schema cho TypeScript

```typescript
// user.validation.ts
export const UpdateUserSchema = z.object({
  email: z.string().email().optional(),
  phone: z.string().optional(),
});
export type UpdateUserBody = z.infer<typeof UpdateUserSchema>;

// Controller
const payload = req.body as UpdateUserBody;
```

### 🗂 File Naming
- **Controllers**: `*.controller.ts`
- **Services**: `*.service.ts`
- **Repositories**: `*.repository.ts`
- **Routes**: `*.route.ts`
- **Validation**: `*.validation.ts`

### 🔄 Soft Delete Pattern
- Tất cả models quan trọng có `deletedAt` field
- Repository có method `softDelete(id)`
- Queries luôn filter `deletedAt IS NULL`

```typescript
// Repository
async findAll() {
  return prisma.vessel.findMany({
    where: { deletedAt: null }
  });
}

async softDelete(id: string) {
  return prisma.vessel.update({
    where: { id },
    data: { deletedAt: new Date() }
  });
}
```

### 🔐 Security Best Practices
1. **Never expose password hashes** trong API responses
2. **Validate user roles** trước khi thực hiện operations
3. **Sanitize inputs** (Zod tự động làm)
4. **Use parameterized queries** (Prisma tự động)
5. **JWT expiry**: Access Token (1h), Refresh Token (7d)

### 📦 Response Format
**Standard API Response:**
```typescript
// Success
{ 
  status: 'success', 
  data: { ... } 
}

// Success with pagination
{ 
  status: 'success', 
  data: {
    items: [...],
    total: 100,
    limit: 20,
    offset: 0
  }
}

// Error (handled by middleware)
{ 
  status: 'error', 
  message: 'Không tìm thấy tàu',
  statusCode: 404 
}
```

### 🚀 Prisma Best Practices
1. **Use transactions** cho multiple related operations
2. **Include relations** chỉ khi cần thiết (avoid N+1)
3. **Use select** để giảm data transfer
4. **Raw SQL** chỉ cho PostGIS operations

```typescript
// Transaction example
await prisma.$transaction([
  prisma.trip.create({ data: tripData }),
  prisma.crewAssignment.createMany({ data: crewData })
]);

// Include relations
const vessel = await prisma.vessel.findUnique({
  where: { id },
  include: { owner: true, trips: true }
});
```

---

## 🎓 Tóm tắt cho AI

**Khi làm việc với dự án này:**
1. ✅ **Luôn** dùng tiếng Anh cho code, tiếng Việt cho user messages
2. ✅ **Follow Layered Architecture**: Controller → Service → Repository
3. ✅ **Throw AppError** trong service layer, catch trong controller
4. ✅ **Validate** với Zod tại controller layer
5. ✅ **Soft delete** thay vì hard delete
6. ✅ **Return standard response format**: `{ status, data/message }`
7. ✅ **PostGIS**: Dùng `prisma.$queryRaw` cho spatial queries
8. ✅ **Security**: Exclude passwordHash, validate roles, use JWT

**Quick Reference:**
- Database Port: **5432**
- ORM: **Prisma** (PostgreSQL + PostGIS)
- Architecture: **Layered** (Controller-Service-Repository)
- Auth: **JWT** (Access + Refresh Token)
- Validation: **Zod**
