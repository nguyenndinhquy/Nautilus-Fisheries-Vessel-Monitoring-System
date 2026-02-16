# 🌊 Nautilus: Distributed Fisheries Vessel Monitoring System

> **Central Documentation Hub**
> _Đây là repository tổng hợp kiến trúc hệ thống. Source code chi tiết nằm ở các module bên dưới._

---

## 🏗 System Architecture (Kiến trúc hệ thống)

Dưới đây là sơ đồ luồng dữ liệu (Data Flow) giữa các module:

```mermaid
graph LR
    A[📡 FVMMS-Simulator] -->|UDP Stream/NMEA| B(⚙️ FVMMS-ETL)
    B -->|Clean Data| C{🗄️ Database}
    C -->|Query| D[💻 FVMMS-Backend]

    style A fill:#f9f,stroke:#333,stroke-width:2px
    style B fill:#bbf,stroke:#333,stroke-width:2px
    style D fill:#dfd,stroke:#333,stroke-width:2px
```
