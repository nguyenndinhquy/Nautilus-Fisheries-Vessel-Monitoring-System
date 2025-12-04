# MOBILE_APP_FEATURES.md - Các chức năng người dùng

Tài liệu này mô tả các luồng màn hình và chức năng cho ứng dụng Flutter dành cho Ngư dân/Thuyền trưởng.

## 1. Xác thực (Authentication)
**Quy tắc:** Hệ thống quản lý cấp tài khoản, không cho phép đăng ký tự do.
- **Màn hình Đăng nhập (`SignInScreen`):**
  - Input: Mã số tàu (Vessel Code) & Mật khẩu.
  - Action: Gọi API login, lưu JWT token và thông tin User vào Secure Storage.
  - Logic: Nếu đã từng login, hỗ trợ đăng nhập nhanh (Biometric/PIN) hoặc tự động vào trang chủ (Offline mode).
- **Màn hình Quên mật khẩu (`ForgotPasswordScreen`):**
  - Input: Số điện thoại đăng ký.
  - Action: Gửi OTP để reset mật khẩu.

## 2. Trang chủ (Dashboard)
- **Tổng quan:** Hiển thị trạng thái tàu hiện tại (Đang neo đậu / Đang đi biển).
- **Widgets:**
  - **Chuyến đi hiện tại:** Nếu đang đi biển (`IN_PROGRESS`), hiện nút tắt "Viết nhật ký ngay". Nếu đang ở bờ, hiện nút "Tạo chuyến đi mới".
  - **Thời tiết:** Widget thời tiết tại vị trí hiện tại (lấy GPS điện thoại).
  - **Cảnh báo:** Danh sách rút gọn các cảnh báo chưa đọc (Bão, Vùng cấm).

## 3. Quản lý Chuyến đi (Trip Management)
- **Danh sách chuyến đi (`TripListPage`):**
  - Tab 1: Chuyến đi hiện tại (Active).
  - Tab 2: Lịch sử chuyến đi (History - Completed/Cancelled).
- **Tạo chuyến đi mới (`CreateTripPage`):**
  - **Context:** Chỉ hiển thị khi tàu không trong trạng thái `IN_PROGRESS`.
  - **Auto-fill:** Tên tàu, Tên thuyền trưởng (lấy từ thông tin đăng nhập).
  - **Input:** Cảng xuất phát, Thời gian dự kiến, Danh sách thuyền viên (chọn từ danh sách Crew có sẵn).
- **Chi tiết chuyến đi (`TripDetailPage`):**
  - Hiển thị trạng thái phê duyệt (Pending/Approved).
  - Nút hành động: "Bắt đầu đi" (khi Approved), "Yêu cầu kết thúc" (khi muốn về bờ).

## 4. Nhật ký Khai thác (Fishing Logbook)
**Quy tắc:** Chỉ cho phép ghi nhật ký khi Chuyến đi đang ở trạng thái `IN_PROGRESS`.
- **Danh sách nhật ký (`LogbookListPage`):**
  - Hiển thị list các mẻ lưới trong ngày.
  - Trạng thái Sync: Icon đám mây (Đã đồng bộ) hoặc Icon chấm than (Chưa đồng bộ - đang lưu local).
- **Thêm/Sửa nhật ký (`LogEntryForm`):**
  - **Auto-fill:** Vị trí GPS (Latitude/Longitude) và Thời gian (Time) lấy tự động từ cảm biến điện thoại. Không cho phép sửa tay (hoặc hạn chế).
  - **Input:** Loài cá (Dropdown có hình ảnh), Sản lượng (kg), Phương pháp đánh bắt.
  - **Logic:** Lưu vào SQLite trước, sau đó Background Service tự đẩy lên Server.

## 5. Bản đồ & Giám sát (Map & Monitoring)
- **Màn hình Bản đồ (`MapScreen`):**
  - Hiển thị vị trí hiện tại của tàu (marker).
  - Vẽ các vùng cấm (Red zones) và vùng biên giới biển (dùng Polygon từ API).
  - Cảnh báo nếu tàu đi vào vùng cấm.

## 6. Hồ sơ & Quản lý (Profile & Vessel)
- **Thông tin tàu (`VesselProfile`):** Read-only. Hiển thị thông số kỹ thuật, hạn đăng kiểm.
- **Quản lý Thuyền viên (`CrewManagement`):**
  - Danh sách thuyền viên thường trực.
  - Chức năng: Thêm thuyền viên mới (Upload ảnh, CMND), Xóa thuyền viên.
- **Giấy tờ tàu (`DocumentVault`):** Hiển thị danh sách giấy phép điện tử.

## 7. Cài đặt & Tiện ích
- **Cài đặt:** Chuyển đổi ngôn ngữ (Việt/Anh), Cấu hình thông báo.
- **Đồng bộ dữ liệu:** Nút bấm thủ công "Đồng bộ ngay" (Force Sync) để đẩy dữ liệu offline lên server khi về bờ có wifi.