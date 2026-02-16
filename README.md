# 🌊 Nautilus: Distributed Fisheries Vessel Monitoring System

> **Central Documentation Hub**
> _Nơi điều phối và quản lý toàn bộ hệ sinh thái giám sát hành trình tàu cá Nautilus._

---

## 🧭 Navigation Hub (Trung tâm điều hướng)

Dự án được chia thành các module độc lập để tối ưu hóa khả năng mở rộng và bảo trì. Chọn module bạn muốn khám phá:

| Module             | Chức năng chính                             | Công nghệ              | Link                                                                 |
| :----------------- | :------------------------------------------ | :--------------------- | :------------------------------------------------------------------- |
| **⚙️ Backend**     | RESTful API, Xử lý dữ liệu VMS, Auth, GIS   | Node.js, PostGIS       | [Explore →](https://github.com/your-username/nautilus-backend)       |
| **📱 Mobile App**  | Giám sát tàu cho ngư dân, Cảnh báo vùng cấm | Flutter / React Native | [Explore →](https://github.com/your-username/nautilus-client-mobile) |
| **🖥 Dashboard**   | Web quản trị, Thống kê, Quản lý đội tàu     | React / Vue            | [Explore →](https://github.com/your-username/nautilus-dashboard)     |
| **🛰 VMS Virtual** | Mô phỏng thiết bị VMS, Test luồng dữ liệu   | Python / Go            | [Explore →](https://github.com/your-username/nautilus-vms-virtual)   |

---

## 🏗 System Architecture (Kiến trúc hệ thống)

Sơ đồ mô tả luồng dữ liệu từ thiết bị mô phỏng đến giao diện người dùng:

```mermaid
graph TD
    subgraph "Data Source"
        A[📡 VMS-Virtual]
    end

    subgraph "Processing Layer"
        B(⚙️ FVMMS-ETL)
        C{🗄️ PostgreSQL / PostGIS}
    end

    subgraph "Service Layer"
        D[💻 Nautilus-Backend]
    end

    subgraph "Consumer Layer"
        E[📱 Mobile Client]
        F[🖥 Web Dashboard]
    end

    A -->|UDP/NMEA| B
    B -->|Clean Data| C
    C <-->|Query/Spatial| D
    D -->|REST/Socket| E
    D -->|REST/Socket| F

    style A fill:#f9f,stroke:#333
    style D fill:#dfd,stroke:#333
    style C fill:#fff4dd,stroke:#d4a017
```

---

## 🚀 Getting Started

1. **Clone project tổng**: Đây chỉ là repository tài liệu.
2. **Setup Backend**: Làm theo hướng dẫn tại [Nautilus-Backend](https://github.com/your-username/nautilus-backend).
3. **Chạy VMS-Virtual**: Để có dữ liệu mẫu chạy thử hệ thống.
4. **Khởi chạy Clients**: Mobile hoặc Dashboard để xem kết quả.

---

## 🛠 Core Tech Stack

- **GIS**: PostGIS, Leaflet/Mapbox.
- **Backend**: Node.js/FastAPI.
- **Frontend**: Modern Web & Mobile frameworks.
- **DevOps**: Docker, Github Actions.

---

Vietnam Fisheries Vessel Monitoring Project - 2024
