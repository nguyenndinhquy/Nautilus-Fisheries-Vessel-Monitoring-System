# FVMMS Backend - Tổng Quan Hệ Thống

**Fishing Vessel Monitoring and Management System**  
*Hệ thống Giám sát và Quản lý Tàu cá*

**Last Updated:** 2025-11-27

---

## 📋 Tổng quan

FVMMS là hệ thống quản lý tàu cá toàn diện, giúp quản lý hoạt động đánh bắt, giám sát vị trí, đảm bảo tuân thủ quy định và cung cấp báo cáo phân tích cho các bên liên quan (chủ tàu, thuyền trưởng, cơ quan quản lý).

---

## ✅ Những gì đã triển khai

### 🏗 Giai đoạn 1: Core Infrastructure (Hoàn thành)

#### **Tech Stack & Architecture**
- ✅ **Backend Framework**: Node.js + Express.js + TypeScript
- ✅ **ORM**: Prisma với PostgreSQL (port 5432) + PostGIS extension
- ✅ **Architecture**: Layered Architecture (Controller → Service → Repository)
- ✅ **Authentication**: JWT-based (Access Token + Refresh Token)
- ✅ **Validation**: Zod schemas
- ✅ **Error Handling**: Centralized error middleware với custom AppError
- ✅ **Security**: Helmet, CORS, Rate limiting

#### **Database Schema**
- ✅ 27 models (User, Vessel, Trip, Crew, FishingLog, VMSData, etc.)
- ✅ 18 enums (UserRole, VesselStatus, TripStatus, ApprovalStatus, etc.)
- ✅ PostGIS integration cho spatial data (lat/lon → geom)

#### **User Roles**
- `admin` - Quản trị viên hệ thống
- `government` - Cơ quan quản lý nhà nước  
- `fleet_owner` - Chủ tàu
- `captain` - Thuyền trưởng
- `fisherman` - Thuyền viên

---

### 🚢 Giai đoạn 2: Vessel Management System (Hoàn thành)

#### **Vessel CRUD Operations**
- ✅ Create vessel with owner assignment
- ✅ Get vessel by ID / Get all vessels (pagination + filters)
- ✅ Update vessel information
- ✅ Soft delete vessel

**Endpoints:**
```
POST   /api/vessels/management          ← Create (Admin/Gov/Owner)
GET    /api/vessels/management          ← List with filters
GET    /api/vessels/management/:id      ← Get details
PUT    /api/vessels/management/:id      ← Update
DELETE /api/vessels/management/:id      ← Soft delete
```

#### **Captain Assignment System** ⭐ *NEW*
Hệ thống phân công thuyền trưởng cho tàu - một trong những điểm nổi bật của dự án.

**Key Features:**
- ✅ Assign captain to vessel (with join/leave dates)
- ✅ Only ONE active captain per vessel at a time
- ✅ Auto-deactivate previous captain when assigning new one
- ✅ Assignment history tracking
- ✅ Captain can view their assigned vessels
- ✅ Authorization middleware: `requireCaptainOfVessel`

**Endpoints:**
```
POST   /api/vessels/:vesselId/captain              ← Assign captain (Admin/Gov/Owner)
GET    /api/vessels/:vesselId/captain              ← Get active captain
GET    /api/vessels/:vesselId/captain/history      ← Assignment history
DELETE /api/vessels/:vesselId/captain/:id          ← Deactivate assignment
GET    /api/vessels/captain/me/vessels             ← Captain's vessels
```

**Authorization Chain:**
```
Captain Authorization → Vessel → Trip → Fishing Log
```

#### **VMS Tracking Module**
- ✅ Save VMS data (latitude, longitude, geom)
- ✅ Get vessel current position
- ✅ Get vessel track history
- ✅ Real-time position updates

#### **Document Management**
- ✅ Upload vessel documents
- ✅ Document approval workflow
- ✅ Document expiry alerts

#### **VMS Device Management**
- ✅ Register VMS device to vessel
- ✅ Monitor device status (online/offline)
- ✅ Device health check

---

### ⚓ Giai đoạn 3: Trip Management (Hoàn thành)

#### **Trip Planning Module**
- ✅ **Create trip** - Only captain/owner/admin
  - **Authorization**: Verify user is captain of vessel OR owner OR admin/gov
  - Tự động generate `tripCode` nếu không cung cấp
  - Initial status: `planned`, approval: `pending`
  
- ✅ **Trip Status Workflow**:
  ```
  planned → approved → in_progress → completed/cancelled
  ```
  - Trip phải được approve trước khi start
  - Validate status transition
  
- ✅ **Approval Workflow**
  - Only Admin/Government can approve trips
  - Track `approvedBy` and `approvalNotes`
  
- ✅ **Crew Assignment to Trip**
  - Assign crew với role (engineer, cook, etc.)
  - Track join/leave dates

**Endpoints:**
```
POST   /api/trips/planning                  ← Create trip (Captain auth)
GET    /api/trips/planning                  ← List all trips
GET    /api/trips/planning/me               ← Captain's trips only
GET    /api/trips/planning/:id              ← Trip details
PUT    /api/trips/planning/:id              ← Update trip
PATCH  /api/trips/planning/:id/status       ← Update status
PATCH  /api/trips/planning/:id/approve      ← Approve (Admin/Gov)
DELETE /api/trips/planning/:id              ← Delete (Admin/Gov)
POST   /api/trips/planning/:id/crew         ← Assign crew
GET    /api/trips/planning/:id/crew         ← List crew
```

**Integration with Captain Assignment:**
- Captain chỉ tạo trip cho tàu mà họ được assigned
- Khi captain bị deactivate → không tạo trip được nữa
- `GET /trips/planning/me` trả về trips của tất cả vessels được assigned

---

### 👥 Giai đoạn 4: Crew Management (Hoàn thành)

#### **Photo Upload Infrastructure** 📸
- ✅ **Multer configuration** - File upload với local storage
- ✅ **Storage location**: `/uploads` folder
- ✅ **Validation**: JPG, PNG only, max 5MB
- ✅ **Static file serving**: Access at `/uploads/*`

**Endpoint:**
```
POST /api/upload
Content-Type: multipart/form-data

Response: { url: "/uploads/uuid.jpg" }
```

#### **Crew Directory Module**
- ✅ **Create crew member**
  - **Authorization**: Owner/Captain/Admin
  - Check `canManageCrew(userId, vesselId, userRole)`
  - Upload crew photo + ID document
  - Duplicate check by `citizenId`

- ✅ **Crew CRUD operations**
  - List crew with search & pagination
  - Update crew info (Admin/Gov only)
  - Delete crew (Admin/Gov only)

- ✅ **Certificate Management**
  - Add certificate to crew
  - Track expiry date
  - Certificate status: valid/expired/revoked
  - Upload certificate scans

**Endpoints:**
```
POST   /api/crew                        ← Create (Owner/Captain/Admin)
GET    /api/crew                        ← List with search
GET    /api/crew/:id                    ← Get details
PUT    /api/crew/:id                    ← Update (Admin/Gov)
DELETE /api/crew/:id                    ← Delete (Admin/Gov)
POST   /api/crew/:id/certificate        ← Add certificate
GET    /api/crew/:id/certificates       ← List certificates
GET    /api/crew/:id/assignments        ← Get trip assignments
```

#### **Flexible Approval Workflow**
- ✅ Crew can be created and used immediately (status: `pending`)
- ✅ Government can review and approve later (không blocking)
- ✅ Optional future enhancement: approval endpoint

**Authorization Logic:**
```typescript
canManageCrew = 
  - Admin/Government (always) OR
  - Vessel Owner (vessel.ownerId === userId) OR
  - Assigned Captain (isCaptainOfVessel === true)
```

---

## 🎯 Use Cases Chính

### Use Case 1: Quản lý Tàu cá (Vessel Owner)
1. **Đăng ký tàu mới**
   - Owner create vessel với thông tin đầy đủ
   - Upload documents (giấy phép, chứng chỉ)
   - Submit for government approval

2. **Phân công Thuyền trưởng**
   - Owner assign captain to vessel
   - Captain nhận notification
   - Captain có quyền quản lý trip và crew

3. **Quản lý Thuyền viên**
   - Owner/Captain create crew members
   - Upload crew photos & ID documents
   - Add certificates (seamanship, radio, safety)

### Use Case 2: Lập Kế Hoạch Chuyến Đi (Captain)
1. **Tạo Trip**
   - Captain (được assigned) tạo trip cho vessel
   - Fill trip info: departure port, time, expected return
   - Status: `planned`, approval: `pending`

2. **Assign Crew to Trip**
   - Captain assign crew members
   - Specify role: engineer, cook, etc.
   - Track join/leave dates

3. **Approval Process**
   - Submit trip for approval
   - Government/Admin review and approve
   - Status → `approved`

4. **Start Trip**
   - After approval, captain starts trip
   - Status → `in_progress`
   - VMS tracking activated

### Use Case 3: Ghi Nhật Ký Đánh Bắt (Captain)
1. **Requirements** (Business Rule)
   - ✅ Trip status MUST be `in_progress`
   - ✅ Only assigned captain can create logs
   - ✅ Automatic geospatial data capture (PostGIS)

2. **Create Fishing Log** (Module ready, needs captain auth integration)
   - Log catch data: species, weight, location
   - Upload catch photos (using photo infrastructure)
   - Location auto-captured (lat/lon → geom)

3. **View Reports**
   - Total catch by species
   - Catch history by trip
   - Compliance reports

### Use Case 4: Giám Sát và Tuân Thủ (Government)
1. **Approve Documents & Trips**
   - Review vessel registration
   - Approve/reject trips
   - Monitor compliance

2. **Track Vessels**
   - Real-time VMS tracking
   - View vessel positions
   - Track history

3. **Review Crew**
   - Approve crew members
   - Verify certificates
   - Track expiry dates

---

## 🔐 Authorization Matrix

| Feature | Captain (assigned) | Owner | Admin/Gov |
|---------|-------------------|-------|-----------|
| Create Vessel | ❌ | ✅ | ✅ |
| Assign Captain | ❌ | ✅ | ✅ |
| Create Trip | ✅ | ✅ | ✅ |
| Create Crew | ✅ | ✅ | ✅ |
| Approve Trip | ❌ | ❌ | ✅ |
| Create Fishing Log | ✅ | ❌ | ✅ |
| View My Vessels | ✅ | ✅ | ✅ |
| Update Crew | ❌ | ❌ | ✅ |

---

## 📊 API Endpoints Summary

### Authentication
```
POST   /api/auth/register      ← Register new user
POST   /api/auth/login         ← Login (returns tokens)
POST   /api/auth/refresh       ← Refresh access token
POST   /api/auth/logout        ← Logout
POST   /api/auth/change-password
POST   /api/auth/forgot-password
GET    /api/auth/me            ← Get current user profile
```

### User Management
```
GET    /api/user/me            ← Get my profile
PATCH  /api/user/me            ← Update my profile
GET    /api/users              ← List users (Admin only)
POST   /api/users              ← Create user (Admin only)
```

### Vessel Management
```
POST   /api/vessels/management
GET    /api/vessels/management
GET    /api/vessels/management/:id
PUT    /api/vessels/management/:id
DELETE /api/vessels/management/:id
```

### Captain Assignment
```
POST   /api/vessels/:vesselId/captain
GET    /api/vessels/:vesselId/captain
GET    /api/vessels/:vesselId/captain/history
DELETE /api/vessels/:vesselId/captain/:assignmentId
GET    /api/vessels/captain/me/vessels
```

### Trip Management
```
POST   /api/trips/planning
GET    /api/trips/planning
GET    /api/trips/planning/me
GET    /api/trips/planning/:id
PUT    /api/trips/planning/:id
PATCH  /api/trips/planning/:id/status
PATCH  /api/trips/planning/:id/approve
POST   /api/trips/planning/:id/crew
```

### Crew Management
```
POST   /api/crew
GET    /api/crew
GET    /api/crew/:id
PUT    /api/crew/:id
DELETE /api/crew/:id
POST   /api/crew/:id/certificate
GET    /api/crew/:id/certificates
```

### File Upload
```
POST   /api/upload             ← Upload photo/document
GET    /uploads/:filename      ← Access uploaded file
```

**Total Endpoints Implemented:** 40+

---

## 🛠 Tech Stack Details

### Backend
- **Runtime**: Node.js + TypeScript
- **Framework**: Express.js
- **ORM**: Prisma 6.16.3
- **Database**: PostgreSQL (port 5432) + PostGIS
- **Authentication**: JWT (jsonwebtoken)
- **Validation**: Zod
- **File Upload**: Multer (local storage)
- **Security**: Helmet, CORS, Rate Limiting

### Architecture
```
Controller Layer → Service Layer → Repository Layer → Database
     ↓                  ↓                ↓
  HTTP handlers     Business logic    Prisma queries
  Validation        Authorization     PostGIS queries
```

### Project Structure
```
src/
├── api/
│   ├── auth/              ← Authentication
│   ├── user/              ← User management
│   ├── vessels/           ← Vessel management
│   │   ├── management/    ← CRUD
│   │   ├── captain/       ← Captain assignment
│   │   ├── tracking/      ← VMS data
│   │   ├── documents/     ← Documents
│   │   └── devices/       ← VMS devices
│   ├── trips/
│   │   ├── planning/      ← Trip CRUD
│   │   └── fishing-logs/  ← Fishing logs
│   ├── crew/              ← Crew management
│   └── upload/            ← File uploads
├── core/
│   ├── config/            ← Configuration
│   ├── middlewares/       ← Auth, validation, error
│   ├── errors/            ← Custom errors
│   └── utils/             ← Helpers
└── app.ts                 ← Express app
```

---

## 📈 Tiến độ dự án

### ✅ Hoàn thành (70%)
- Giai đoạn 1: Core Infrastructure
- Giai đoạn 2: Vessel Management System
- Giai đoạn 3: Trip Management (Planning)
- Giai đoạn 4: Crew Management

### 🚧 Đang ở phase tiếp theo
- Giai đoạn 5: Fishing Logs (module ready, cần integrate captain auth)
- Trip Monitoring (link VMS data to trip)

### 📋 Chưa triển khai
- Geospatial & Compliance (geofencing, violations)
- Alerts & Notifications (FCM/APNS)
- Weather integration
- Offline sync
- Reports & Analytics
- System administration (audit logs, settings)

---

## 🎓 Key Design Decisions

### 1. **Captain as Actor, Not Vessel Property**
- ✅ Captain là một **User** với role `captain`
- ✅ **VesselCaptainAssignment** table quản lý assignment
- ✅ Tracking assignment history với join/leave dates
- ✅ Cho phép captain change mà không ảnh hưởng data integrity

**Benefits:**
- Individual accountability (mỗi captain có login riêng)
- Audit trail đầy đủ
- Flexible reassignment
- No shared passwords

### 2. **Flexible Approval Workflow**
- ✅ Upload → Use immediately → Approve later
- ❌ NOT: Upload → Wait for approval → Then use

**Benefits:**
- No blocking operations
- Faster workflow for owners/captains
- Government can still review and enforce compliance

### 3. **Layered Architecture**
- ✅ Clear separation: Controller → Service → Repository
- ✅ Authorization in Service layer
- ✅ Validation in Controller layer
- ✅ Database operations in Repository layer

### 4. **Soft Delete Pattern**
- ✅ All important entities có `deletedAt` field
- ✅ Preserve data for audit và reporting
- ✅ Can restore if needed

---

## 🔒 Security Features

- ✅ JWT-based authentication
- ✅ Role-based access control (RBAC)
- ✅ Password hashing (bcrypt)
- ✅ Input validation (Zod)
- ✅ SQL injection prevention (Prisma)
- ✅ CORS configuration
- ✅ Rate limiting
- ✅ Helmet security headers
- ✅ Authorization middleware
- ✅ Never expose password hashes in API responses

---

## 📝 Testing Recommendations

### Manual Testing Flow
1. **User Registration & Login**
2. **Vessel Creation** (as fleet_owner)
3. **Captain Assignment** (assign user with captain role)
4. **Trip Creation** (as assigned captain)
5. **Crew Management** (create crew, upload photos)
6. **Crew Assignment to Trip**
7. **Trip Approval** (as admin/government)
8. **Fishing Log Creation** (when trip is in_progress)

### Test Data
- Create users with different roles
- Create vessels with different owners
- Assign captains to vessels
- Create trips at various statuses
- Upload test photos

---

## 🚀 Next Steps

### Immediate Priorities
1. ✅ **Fishing Logs Integration** - Add captain authorization
2. ✅ **Trip Monitoring** - Link VMS data to active trips
3. ✅ **Testing** - End-to-end testing of all flows

### Future Enhancements
1. **Geofencing** - Define zones, detect violations
2. **Real-time Alerts** - Weather, storms, boundary violations
3. **Mobile App** - Flutter app with offline sync
4. **Analytics Dashboard** - Catch statistics, compliance scores
5. **Cloud Storage** - Migrate from local to S3/Cloudinary
6. **WebSocket** - Real-time VMS tracking
7. **PDF Reports** - Generate compliance reports

---

## 📚 Documentation

- `TODO.md` - Task tracking and progress
- `AI_CONTEXT.md` - Tech stack và conventions
- `PROJECT_STRUCTURE.md` - Codebase structure
- Walkthroughs:
  - `captain_walkthrough.md` - Captain Assignment implementation
  - `trip_walkthrough.md` - Trip Management with authorization
  - `crew_walkthrough.md` - Crew Management with photo upload

---

## 💡 Kết luận

FVMMS backend đang trong giai đoạn phát triển tốt với **70% core features hoàn thành**. Hệ thống có:
- ✅ Kiến trúc rõ ràng, dễ maintain
- ✅ Authorization chặt chẽ theo roles
- ✅ Business logic đúng với thực tế ngành cá
- ✅ Codebase sạch với TypeScript + Prisma
- ✅ Ready for production deployment (với complete testing)

**Điểm nổi bật:** Captain Assignment System - giải pháp unique cho việc quản lý thuyền trưởng với full audit trail và individual accountability.
