# Database Seeding Guide

## Mô tả

Script này sẽ tạo dữ liệu mẫu cho hệ thống FVMMS (Fishing Vessel Monitoring and Management System) để test.

## Dữ liệu được tạo

### 1. **Users (6 người dùng)**
- **Admin**: `admin_user` / `Admin@123`
- **Government Officials**: 
  - `gov_official` / `Gov@123`
  - `fisher04` / `Fisher@123`
- **Fleet Owner**: `fleet_owner_01` / `Owner@123`
- **Captain**: `captain_nam` / `Captain@123`
- **Fisherman**: `fisher01` / `Fisher@123`

### 2. **Species (5 loài cá)**
- Cá ngừ (TUN)
- Mực ống (SQD)
- Tôm (SHR)
- Cá thu (MAC)
- Cá hồng (SNP)

### 3. **Vessels (3 tàu cá)**
- **Ngư Dân 01** (VN-DN-12345) - Trawler, hoạt động
- **Hải Phong 02** (VN-QN-67890) - Longliner, hoạt động
- **Biển Đông 03** (VN-NTR-11111) - Purse Seiner, đang bảo trì

### 4. **Certificates**
- Giấy phép đánh bắt
- Giấy chứng nhận an toàn
- Một số đã hết hạn để test

### 5. **Crew (4 thuyền viên)**
- Nguyễn Văn An (Chief Engineer)
- Trần Văn Bình (First Mate)
- Lê Thị Cúc (Deck Hand)
- Phạm Văn Dũng (Engineer)

### 6. **Trips (3 chuyến đi)**
- 1 chuyến đã hoàn thành
- 1 chuyến đang diễn ra
- 1 chuyến đang chờ phê duyệt

### 7. **Fishing Logs (4 nhật ký)**
- Dữ liệu đánh bắt từ các chuyến đi
- Bao gồm vị trí GPS, trọng lượng, loài cá

### 8. **VMS Data (10 điểm)**
- Dữ liệu định vị từ thiết bị VMS
- Cập nhật mỗi 30 phút

## Cách sử dụng

### Bước 1: Reset database (nếu cần)

```bash
# Xóa và tạo lại database
npx prisma migrate reset --force

# Hoặc chỉ chạy migrations
npx prisma migrate deploy
```

### Bước 2: Chạy seed script

```bash
# Sử dụng Prisma seed command (khuyến nghị)
npx prisma db seed

# Hoặc chạy trực tiếp
npx ts-node prisma/seed.ts
```

### Bước 3: Kiểm tra dữ liệu

```bash
# Mở Prisma Studio để xem dữ liệu
npx prisma studio
```

## Kết quả mong đợi

Sau khi chạy seed thành công, bạn sẽ thấy:

```
🎉 Seed completed successfully!
═══════════════════════════════════════
👥 Users: 6
🐟 Species: 5
🚢 Vessels: 3
👨‍✈️ Captain Assignments: 1
📜 Vessel Certificates: 4
👷 Crew Members: 4
📋 Crew Certificates: 3
⛵ Trips: 3
🔗 Crew Assignments: 5
📝 Fishing Logs: 4
📡 VMS Data Points: 10
═══════════════════════════════════════
```

## Test Cases có thể thực hiện

### Authentication & Authorization
- ✅ Login với các role khác nhau
- ✅ Test permissions theo role

### Vessel Management
- ✅ Xem danh sách tàu
- ✅ Xem chi tiết tàu
- ✅ Kiểm tra certificates hết hạn

### Trip Management
- ✅ Tạo chuyến đi mới
- ✅ Phê duyệt chuyến đi (Government)
- ✅ Xem trạng thái chuyến đi

### Crew Management
- ✅ Gán thuyền viên vào chuyến đi
- ✅ Kiểm tra certificates của crew

### Fishing Logs
- ✅ Tạo nhật ký đánh bắt
- ✅ Sync logs (pending/synced status)
- ✅ Xem lịch sử đánh bắt

### VMS Tracking
- ✅ Xem vị trí hiện tại của tàu
- ✅ Theo dõi lịch sử di chuyển

## Lưu ý

1. **UUIDs cố định**: Script sử dụng UUIDs cố định cho users để dễ dàng test và debug
2. **Passwords**: Tất cả mật khẩu đều được hash với bcrypt
3. **Timestamps**: Sử dụng thời gian gần đây để dữ liệu có vẻ thực tế
4. **Geospatial Data**: Tọa độ GPS sử dụng khu vực biển Đà Nẵng (16°N, 108°E)

## Xóa dữ liệu

Nếu muốn xóa tất cả dữ liệu và chạy lại:

```bash
# Reset toàn bộ database
npx prisma migrate reset

# Database sẽ tự động chạy seed sau khi reset
```

## Troubleshooting

### Lỗi: "Cannot find module '@prisma/client'"
```bash
npx prisma generate
```

### Lỗi: "Database connection failed"
Kiểm tra file `.env` và đảm bảo `DATABASE_URL` đúng:
```
DATABASE_URL="postgresql://postgres:password@localhost:5432/fvmms"
```

### Lỗi: "Unique constraint failed"
Chạy lại với reset:
```bash
npx prisma migrate reset --force
```

## API Testing với Postman/Thunder Client

Sau khi seed, bạn có thể test các endpoints:

### 1. Login
```http
POST http://localhost:5000/api/auth/login
Content-Type: application/json

{
  "username": "captain_nam",
  "password": "Captain@123"
}
```

### 2. Get Vessels
```http
GET http://localhost:5000/api/vessels
Authorization: Bearer <your_token>
```

### 3. Get Trips
```http
GET http://localhost:5000/api/trips
Authorization: Bearer <your_token>
```

---

**Happy Testing! 🚢⚓**
