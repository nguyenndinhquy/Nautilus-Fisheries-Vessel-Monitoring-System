# Cấu trúc thư mục `src`

Dưới đây là mô tả chi tiết về cấu trúc thư mục `src` của dự án, giải thích vai trò của từng thành phần.

```
src/
├── app.ts                  # File khởi tạo và cấu hình chính của Express server.
├── swagger.ts              # Cấu hình Swagger để tạo tài liệu API.
│
├── api/                    # Chứa toàn bộ business logic, được chia theo từng module (feature).
│   │
│   ├── auth/               # Module xác thực người dùng.
│   │   ├── auth.controller.ts  # Tầng controller, nhận request và trả về response.
│   │   ├── auth.repository.ts  # Tầng repository, tương tác trực tiếp với database.
│   │   ├── auth.route.ts       # Định nghĩa các API endpoint cho module auth.
│   │   ├── auth.service.ts     # Tầng service, xử lý business logic.
│   │   └── auth.validation.ts  # Định nghĩa các schema để validate request body.
│   │
│   └── vessel/             # Module quản lý tàu cá (ví dụ về cấu trúc lồng nhau).
│       │
│       ├── vessel.route.ts     # Router chính, tổng hợp các route con của module vessel.
│       │
│       ├── common/             # Chứa các thành phần dùng chung trong module vessel.
│       │   ├── vessel.dto.ts       # Data Transfer Objects.
│       │   └── vessel.interfaces.ts# Các interface.
│       │
│       ├── management/         # Chức năng con: Quản lý thông tin tàu.
│       │   ├── management.controller.ts
│       │   ├── management.route.ts
│       │   ├── management.service.ts
│       │   └── management.validation.ts
│       │
│       ├── tracking/           # Chức năng con: Theo dõi hành trình.
│       │   ├── tracking.controller.ts
│       │   ├── tracking.route.ts
│       │   └── tracking.service.ts
│       │
│       └── documents/          # Chức năng con: Quản lý giấy tờ.
│           ├── documents.controller.ts
│           ├── documents.route.ts
│           └── documents.service.ts
│
└── core/                   # Chứa các thành phần cốt lõi, dùng chung cho toàn bộ ứng dụng.
    │
    ├── config/             # Cấu hình ứng dụng.
    │   ├── db.config.ts      # Cấu hình kết nối Prisma (database).
    │   └── index.ts          # (Thường dùng để export các config).
    │
    ├── middlewares/        # Các middleware xử lý request.
    │   ├── auth.middleware.ts  # Middleware xác thực JWT, phân quyền.
    │   ├── error.middleware.ts # Middleware xử lý lỗi tập trung.
    │   └── validation.middleware.ts # Middleware để validate request dựa trên schema.
    │
    └── utils/              # Các hàm tiện ích.
        ├── hash.util.ts      # Tiện ích mã hóa và so sánh mật khẩu (bcrypt).
        ├── jwt.util.ts       # Tiện ích tạo và xác thực JSON Web Token.
        └── logger.util.ts    # Tiện ích ghi log.
```

## Luồng hoạt động của một Request

1.  **`app.ts`**: Request được gửi đến server, Express nhận và chuyển đến router tương ứng (ví dụ: `/api/auth`).
2.  **`api/{feature}/{feature}.route.ts`**: Router của module xử lý request.
3.  **`core/middlewares/*.middleware.ts`**: Các middleware (nếu có) được thực thi (ví dụ: `authenticate` để kiểm tra token, `validate` để kiểm tra dữ liệu).
4.  **`api/{feature}/{feature}.controller.ts`**: Controller nhận request đã được xử lý, gọi service tương ứng để thực hiện business logic.
5.  **`api/{feature}/{feature}.service.ts`**: Service xử lý logic nghiệp vụ, gọi đến repository để thao tác với dữ liệu.
6.  **`api/{feature}/{feature}.repository.ts`**: Repository thực hiện các truy vấn đến database (thông qua Prisma).
7.  **Controller -> Response**: Service trả kết quả về cho Controller, Controller định dạng và gửi response về cho client.
8.  **`core/middlewares/error.middleware.ts`**: Nếu có lỗi xảy ra ở bất kỳ đâu, middleware lỗi sẽ bắt lại và gửi về một response lỗi có cấu trúc thống nhất.
