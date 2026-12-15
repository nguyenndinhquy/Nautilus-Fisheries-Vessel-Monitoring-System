Đối tượng: Thuyền trưởng (Captain) Mục tiêu: Hoạt động trơn tru trong môi trường mất mạng (Offline-first).

1. UC-M01: Đăng nhập & Tự chọn Tàu (Smart Login)
Actor: Captain.

Luồng chính:

User nhập username/password.

Hệ thống xác thực, lưu Token.

Hệ thống tự động gọi API lấy danh sách tàu được phân công.

Nếu có 1 tàu: Tự động chọn và lưu Cache (xử lý logic "Self-healing" nếu ID tàu cũ bị xóa).

Chuyển vào Dashboard.

Trạng thái 2-3 ngày tới: ✅ Đã hoàn thành (cần test lại kỹ luồng cache).

2. UC-M02: Lập Kế hoạch Chuyến đi (Trip Planning)
Actor: Captain.

Luồng chính:

User chọn "Tạo chuyến đi".

Nhập: Cảng đi, Ngày đi (Auto UTC), Ngày về.

Bấm "Lưu".

Hệ thống gửi API POST /trips/planning.

Hệ thống lưu Trip vào Local DB để xem offline.

Trạng thái 2-3 ngày tới: ✅ Đã hoàn thành logic (cần test UI hiển thị trạng thái Pending Approval).

3. UC-M03: Ghi Nhật ký Khai thác (Fishing Log Entry) - ƯU TIÊN SỐ 1 🌟
Actor: Captain.

Điều kiện: Đang ở trạng thái Offline (Trên biển).

Luồng chính:

User vào chi tiết Trip đang chạy (In Progress).

Bấm nút (+) thêm nhật ký.

Hệ thống tự động lấy GPS (Location Service).

User nhập: Loài cá (Dropdown), Sản lượng (Kg), Chụp ảnh (Camera).

Bấm "Lưu".

Hệ thống lưu vào SQLite với syncStatus = 0.

UI hiển thị icon "Đồng hồ cát" (Chưa sync).

4. UC-M04: Đồng bộ Dữ liệu (Data Sync) - ƯU TIÊN SỐ 2 🌟
Actor: Captain / Hệ thống (Background).

Điều kiện: Có mạng Internet trở lại.

Luồng chính:

User bấm nút "Đồng bộ ngay" (hoặc Auto timer).

App quét SQLite tìm các log có syncStatus = 0.

Gửi API POST /fishing-logs/bulk (hoặc từng cái).

Nếu thành công: Update SQLite syncStatus = 1.

UI chuyển icon sang "Tích xanh v" (Đã sync).