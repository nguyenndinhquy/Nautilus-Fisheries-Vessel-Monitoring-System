# MOBILE_TECHNICAL_CONTEXT.md - Ngữ cảnh kỹ thuật

Sử dụng tài liệu này làm kim chỉ nam kỹ thuật khi generate code cho Mobile App.

## 1. Tech Stack

- **Framework:** Flutter (phiên bản mới nhất).
- **State Management:** Riverpod (hoặc Provider - tùy bạn chọn).
- **Local Database:** `sqflite` (để lưu Trip và Logbook khi mất mạng).
- **Networking:** `Dio` (với Interceptors để xử lý JWT Token và Auto-retry).

## 2. Chiến lược Offline-first (Quan trọng)

Ứng dụng này được sử dụng trên biển (không có Internet).

- **Write:** Mọi hành động "Tạo/Sửa" (Trip, Logbook) phải lưu vào `sqflite` trước.
- **Sync:** Sử dụng thư viện `workmanager` hoặc logic kiểm tra mạng (`connectivity_plus`) để đẩy dữ liệu lên API khi có mạng.
- **Read:** Hiển thị dữ liệu từ Local DB để app chạy nhanh, chỉ fetch API để update Local DB khi có mạng.

## 3. UI/UX Guidelines

- **Theme:** Màu chủ đạo xanh biển (Navy Blue). Giao diện high-contrast để dễ nhìn dưới ánh nắng mặt trời.
- **Input:** Các ô nhập liệu (Input field) cần to, rõ ràng (ngư dân thao tác bằng tay ướt/đang làm việc).
- **Validation:** Báo lỗi ngay lập tức (Real-time validation). Ví dụ: Sản lượng nhập vào không được âm.

## 4. API Integration Rules

- Base URL: `https://api.fvmms.com/api/v1`
- Auth Header: `Authorization: Bearer <access_token>`
- Xử lý lỗi 401: Tự động dùng Refresh Token để lấy Access Token mới. Nếu thất bại, đá về màn hình Login.

## 5. Data Models (Mapping với Backend)

- **Vessel:** `id, name, code, ownerId, status`
- **Trip:** `id, vesselId, captainId, status (PLANNED, IN_PROGRESS...), departureDate`
- **FishingLog:** `id, tripId, lat, long, catchTime, speciesId, weight, syncStatus`