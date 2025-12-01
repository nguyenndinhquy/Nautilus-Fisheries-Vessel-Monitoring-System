# TODO.md - FVMMS Backend Development

**Kế hoạch tác chiến hàng ngày**  
**Last Updated:** 2025-11-27

---

## 🎯 Mục tiêu hiện tại

### Giai đoạn 1: Core Infrastructure ✅
- [x] Setup project structure (Layered Architecture)
- [x] Setup Prisma ORM + PostgreSQL + PostGIS
- [x] Database schema design (27 models)
- [x] Authentication module (JWT-based)
- [x] User management module (with Search/Create APIs for Owner assignment)
- [x] Error handling middleware
- [x] Validation middleware (Zod)
- [x] Documentation (AI_CONTEXT.md, README.md)

---

## 🚧 Đang làm (In Progress)

### Giai đoạn 2: Vessel Management System ✅
- [x] Vessel CRUD operations (management module)
  - [x] Create vessel (with owner assignment)
  - [x] Get vessel by ID
  - [x] Get all vessels (pagination + filters)
  - [x] Update vessel
  - [x] Soft delete vessel
- [x] Captain Assignment System **NEW**
  - [x] Database schema (VesselCaptainAssignment model)
  - [x] Assign captain to vessel API
  - [x] Get active captain API
  - [x] Captain assignment history
  - [x] Deactivate captain assignment
  - [x] Get captain's assigned vessels
  - [x] Authorization middleware (requireCaptainOfVessel)
- [x] Vessel tracking module (VMS data)
  - [x] Save VMS data (latitude, longitude, geom)
  - [x] Get vessel current position
  - [x] Get vessel track history
  - [x] Real-time position updates
- [x] Vessel documents module
  - [x] Upload vessel documents
  - [x] Document approval workflow
  - [x] Document expiry alerts
- [x] VMS device management
  - [x] Register VMS device to vessel
  - [x] Monitor device status (online/offline)
  - [x] Device health check

---

## 📋 Sắp làm (TODO - Priority Order)

### Giai đoạn 3: Trip Management
- [x] Trip planning module ✅
  - [x] Create trip (with captain authorization check)
  - [x] Update trip status (planned → approved → in_progress → completed)
  - [x] Trip approval workflow
  - [x] Assign crew to trip
  - [x] Integrate with Captain Assignment (only assigned captain can create trips)
- [ ] Trip monitoring module
  - [ ] Link VMS data to trip
  - [ ] Real-time trip tracking
  - [ ] Trip statistics

### Giai đoạn 4: Crew Management **IN PROGRESS**
- [ ] Photo upload infrastructure
  - [ ] Implement file upload endpoint (POST /api/upload)
  - [ ] Local storage setup (/uploads folder)
  - [ ] Image validation (JPG, PNG, max 5MB)
  - [ ] Serve static files
- [ ] Crew directory module
  - [ ] Create crew member (Owner/Captain authorization)
  - [ ] Update crew info
  - [ ] Upload crew photo + ID document
  - [ ] Manage crew certificates
  - [ ] Certificate expiry tracking
- [ ] Crew assignments module
  - [ ] Assign crew to trip (Owner/Captain only)
  - [ ] Track join/leave dates
  - [ ] Crew assignment history
- [ ] Flexible approval workflow
  - [ ] Crew can be used immediately (pending status)
  - [ ] Government review endpoint (approve/reject)

### Giai đoạn 5: Fishing Logs **NEXT PRIORITY**
- [ ] Fishing logs module
  - [ ] Create fishing log entry (Captain auth + trip status check)
  - [ ] Save catch data (species, weight, location)
  - [ ] Store geospatial data (PostGIS)
  - [ ] Upload catch photos (using photo upload infrastructure)
  - [ ] Fishing log reports
  - [ ] Only allow logs when trip status = 'in_progress'

### Giai đoạn 6: Geospatial & Compliance
- [ ] Geofence zones
  - [ ] Define geofence zones (EEZ, territorial, restricted)
  - [ ] Store zone boundaries (PostGIS Polygon)
  - [ ] Zone CRUD operations
- [ ] Boundary violation detection
  - [ ] Real-time violation detection (PostGIS spatial queries)
  - [ ] Create violation alerts
  - [ ] Violation acknowledgment
- [ ] Compliance reports
  - [ ] Generate compliance report
  - [ ] Calculate compliance scores
  - [ ] Export report to PDF

### Giai đoạn 6: Alerts & Notifications
- [ ] Alert system
  - [ ] Create alerts (weather, storm, boundary violation, VMS offline)
  - [ ] Alert severity levels
  - [ ] Alert acknowledgment
- [ ] Notification service
  - [ ] FCM/APNS integration
  - [ ] Send push notifications
  - [ ] Notification history
  - [ ] Device token management

### Giai đoạn 7: Weather & External Data
- [ ] Weather data integration
  - [ ] Fetch weather data from external API
  - [ ] Store weather data (PostGIS)
  - [ ] Weather forecast
- [ ] Storm tracking
  - [ ] Track storm position
  - [ ] Storm forecast path (PostGIS LineString)
  - [ ] Storm alerts

### Giai đoạn 8: Offline Sync
- [ ] Offline queue
  - [ ] Queue offline operations (create/update/delete)
  - [ ] Sync offline data to server
  - [ ] Conflict resolution
- [ ] Sync logs
  - [ ] Track sync history
  - [ ] Sync statistics

### Giai đoạn 9: Reports & Analytics
- [ ] Compliance reports module
  - [ ] Trip compliance reports
  - [ ] Vessel compliance reports
  - [ ] Overall compliance dashboard
- [ ] Analytics dashboard
  - [ ] Catch statistics
  - [ ] Vessel activity statistics
  - [ ] Violation statistics

### Giai đoạn 10: System Administration
- [ ] Audit logging
  - [ ] Log all user actions
  - [ ] View audit logs
  - [ ] Export audit logs
- [ ] System settings
  - [ ] Manage system settings (JSON)
  - [ ] Settings CRUD
- [ ] Event logging
  - [ ] Log system events
  - [ ] Event severity levels

---

## 🐛 Bugs & Issues

### High Priority
- [ ] None

### Medium Priority
- [ ] None

### Low Priority
- [ ] None

---

## 🔧 Technical Debt

- [ ] Add unit tests (Jest)
- [ ] Add integration tests
- [ ] Add API documentation (Swagger)
- [ ] Add database indexes for performance
- [ ] Add database migrations documentation
- [ ] Add error logging (Winston)
- [ ] Add request logging
- [ ] Add rate limiting
- [ ] Add CORS configuration
- [ ] Add security headers (Helmet)
- [ ] Add input sanitization
- [ ] Add API versioning
- [ ] Add caching (Redis)
- [ ] Add database connection pooling
- [ ] Add health check endpoint

---

## 📚 Learning & Research

- [ ] PostGIS spatial queries optimization
- [ ] Real-time tracking with WebSockets
- [ ] Mobile app offline-first architecture
- [ ] Push notification best practices
- [ ] Database performance tuning
- [ ] Docker containerization
- [ ] CI/CD pipeline setup

---

## 📝 Notes

**Quy ước:**
- ✅ = Hoàn thành
- 🚧 = Đang làm
- 📋 = Chưa làm
- 🐛 = Bug/Issue
- 🔧 = Technical Debt

**Cập nhật hàng ngày:**
- Mỗi khi hoàn thành 1 task, đánh dấu [x]
- Mỗi khi bắt đầu 1 task mới, chuyển sang section "Đang làm"
- Update "Last Updated" date ở đầu file
