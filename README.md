# Nautilus — Distributed Fisheries Vessel Monitoring System

**Nautilus** là hệ thống giám sát hành trình tàu cá (Vessel Monitoring System — VMS) theo kiến trúc phân tán. Repository này là **documentation hub**: không chứa mã nguồn, chỉ mô tả kiến trúc tổng thể và điều hướng đến các module.

---

## Mục lục

1. [Các module](#các-module)
2. [Kiến trúc hệ thống](#kiến-trúc-hệ-thống)
3. [Luồng dữ liệu](#luồng-dữ-liệu)
4. [Tech stack](#tech-stack)
5. [Bắt đầu](#bắt-đầu)

---

## Các module

| Module | Vai trò | Công nghệ | Repository |
| :-- | :-- | :-- | :-- |
| **VMS-Virtual** | Mô phỏng thiết bị VMS trên tàu, phát vị trí dạng NMEA qua UDP | — | — |
| **FVMMS-ETL** | Thu nhận, làm sạch và nạp dữ liệu vị trí vào cơ sở dữ liệu | — | — |
| **Backend** | RESTful API, xử lý dữ liệu VMS, xác thực, truy vấn GIS | Node.js, PostgreSQL/PostGIS | [fvmms-backend](https://github.com/nguyenndinhquy/fvmms-backend) |
| **Mobile App** | Giám sát tàu cho ngư dân, cảnh báo vùng cấm | Flutter / React Native | [fvmms-mobile](https://github.com/nguyenndinhquy/fvmms-mobile) |
| **Dashboard** | Web quản trị: thống kê, quản lý đội tàu | React / Vue | [fvmms-desktop](https://github.com/nguyenndinhquy/fvmms-desktop) |

---

## Kiến trúc hệ thống

```mermaid
graph TD
    subgraph "Data Source"
        A[VMS-Virtual]
    end

    subgraph "Processing Layer"
        B(FVMMS-ETL)
        C[(PostgreSQL / PostGIS)]
    end

    subgraph "Service Layer"
        D[Nautilus Backend]
    end

    subgraph "Consumer Layer"
        E[Mobile App]
        F[Web Dashboard]
    end

    A -->|UDP / NMEA| B
    B -->|Clean data| C
    C <-->|Spatial query| D
    D -->|REST / WebSocket| E
    D -->|REST / WebSocket| F
```

---

## Luồng dữ liệu

1. **VMS-Virtual** phát bản tin vị trí theo chuẩn NMEA qua giao thức UDP.
2. **FVMMS-ETL** nhận bản tin, parse, loại bỏ dữ liệu lỗi và ghi vào **PostgreSQL/PostGIS**.
3. **Backend** thực hiện truy vấn không gian (spatial query — truy vấn theo vị trí địa lý) như kiểm tra tàu xâm phạm vùng cấm, tra cứu hành trình.
4. **Mobile App** và **Dashboard** nhận dữ liệu qua REST API và WebSocket (cập nhật thời gian thực).

---

## Tech stack

| Lớp | Công nghệ |
| :-- | :-- |
| Database | PostgreSQL + PostGIS extension |
| Backend | Node.js / FastAPI |
| Mobile | Flutter / React Native |
| Web Dashboard | React / Vue |
| DevOps | Docker, GitHub Actions |

---

## Bắt đầu

Thứ tự khởi chạy để có hệ thống hoạt động đầy đủ:

1. **Backend & Database** — làm theo hướng dẫn tại [fvmms-backend](https://github.com/nguyenndinhquy/fvmms-backend).
2. **FVMMS-ETL** — khởi chạy pipeline nạp dữ liệu.
3. **VMS-Virtual** — phát dữ liệu mẫu vào ETL.
4. **Client** — chạy [Mobile App](https://github.com/nguyenndinhquy/fvmms-mobile) hoặc [Dashboard](https://github.com/nguyenndinhquy/fvmms-desktop) để xem kết quả.

Hướng dẫn cài đặt chi tiết nằm trong README của từng repository.

---

_Vietnam Fisheries Vessel Monitoring Project — 2025_
