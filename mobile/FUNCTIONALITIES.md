# Tổng quan chức năng ứng dụng Quản lý tàu cá

Đây là tài liệu mô tả các chức năng chính của ứng dụng di động "Quản lý tàu cá", được xây dựng dựa trên cấu trúc mã nguồn trong thư mục `lib`.

## 1. Xác thực người dùng

Hệ thống cung cấp đầy đủ các chức năng xác thực để quản lý truy cập của người dùng.

-   **Đăng nhập (`signin_screen.dart`):** Người dùng (thuyền trưởng/chủ tàu) đăng nhập bằng "Mã số tàu" và "Mật khẩu". Hệ thống sẽ gửi yêu cầu đến API để xác thực. Nếu thành công, người dùng sẽ được chuyển đến trang chủ.
-   **Đăng ký (`register_screen.dart`):** Cho phép người dùng mới tạo tài khoản bằng email và mật khẩu.
-   **Quên mật khẩu (`forget_password_screen.dart`):** Hỗ trợ người dùng lấy lại mật khẩu thông qua email hoặc số điện thoại đã đăng ký.

## 2. Trang chủ và Bảng điều khiển (`Homepage.dart`, `dashboard_screen.dart`)

Sau khi đăng nhập, người dùng sẽ thấy trang chủ với các thông tin tổng quan và lối tắt nhanh đến các chức năng quan trọng.

-   **Tổng quan chuyến đi hiện tại:** Hiển thị thông tin về chuyến đi đang diễn ra, bao gồm tên tàu, trạng thái, và tiến độ dự kiến.
-   **Cảnh báo & Thông báo:** Hiển thị các cảnh báo quan trọng như thời tiết xấu, giấy phép sắp hết hạn.
-   **Lối tắt chức năng:** Cung cấp 4 lối tắt chính dưới dạng lưới:
    -   Thông tin chuyến đi
    -   Nhật ký khai thác
    -   Bản đồ & Thời tiết
    -   Hồ sơ tàu

## 3. Quản lý chuyến đi (`features/trip_management/`)

Đây là một trong những chức năng cốt lõi, giúp quản lý toàn bộ vòng đời của một chuyến đi biển.

-   **Danh sách chuyến đi (`trip_list_page.dart`):** Hiển thị chuyến đi hiện tại một cách nổi bật và danh sách các chuyến đi đã hoàn thành trong quá khứ.
-   **Tạo chuyến đi mới (`create_trip_page.dart`):** Một biểu mẫu chi tiết cho phép người dùng nhập thông tin để tạo một chuyến đi mới, bao gồm: tên chuyến đi, tên tàu, thuyền trưởng, ngày khởi hành/kết thúc, cảng đi và số lượng thuyền viên.
-   **Chi tiết chuyến đi (`trip_details_page.dart`):** Hiển thị thông tin chi tiết của một chuyến đi cụ thể khi người dùng chọn từ danh sách.

## 4. Nhật ký khai thác (`features/fishing_logbook/`)

Cho phép thuyền trưởng ghi lại chi tiết các hoạt động đánh bắt trong suốt chuyến đi.

-   **Danh sách ghi chép (`logbook.dart`):** Các ghi chép được nhóm theo ngày và hiển thị dưới dạng danh sách có thể mở rộng (ExpansionTile). Mỗi mục hiển thị tên loài cá và sản lượng.
-   **Thêm/Sửa ghi chép (`detaillogbook.dart`):** Một biểu mẫu để thêm mới hoặc chỉnh sửa một lần đánh bắt, bao gồm các thông tin:
    -   Ngày, giờ
    -   Vị trí (kinh độ, vĩ độ)
    -   Tên loài thủy sản
    -   Số lượng (kg)

## 5. Bản đồ & Thời tiết (`features/map_weather/`)

-   **`Maps.dart`:** Hiện tại, đây là một màn hình giữ chỗ, cho thấy chức năng bản đồ và thời tiết sẽ được tích hợp trong tương lai để cung cấp thông tin trực quan về vị trí và điều kiện thời tiết.

## 6. Quản lý hồ sơ tàu (`features/vessel_manage/`)

Cung cấp một khu vực tập trung để quản lý mọi thông tin liên quan đến tàu cá.

-   **Tổng quan hồ sơ (`dashboard/dashboard_page.dart`):** Hiển thị tóm tắt thông tin về tàu, bao gồm mã số, số lượng giấy phép, và số lượng thuyền viên. Cung cấp điều hướng đến các mục chi tiết hơn.
-   **Thông tin tàu (`information/information_page.dart`):** Hiển thị các thông tin cơ bản và thông số kỹ thuật của tàu như tên, chủ tàu, chiều dài, công suất, năm sản xuất.
-   **Giấy phép của tàu (`documents/documents_page.dart`):** Quản lý danh sách các loại giấy tờ, giấy phép của tàu (đăng ký, khai thác, bảo hiểm...). Chức năng này có khả năng theo dõi ngày hết hạn và cảnh báo khi giấy phép sắp hết hạn hoặc đã hết hạn.
-   **Danh sách thuyền viên (`crew/crew_page.dart`):** Hiển thị danh sách các thuyền viên trên tàu, bao gồm tên, chức vụ và thông tin liên lạc.

## 7. Thông báo (`features/notifications/`)

-   **`General.dart`:** Một màn hình tập hợp tất cả các loại thông báo, từ cập nhật thời tiết, cảnh báo an toàn đến các tin tức khác. Người dùng có thể đánh dấu đã đọc hoặc xóa thông báo.

## 8. Menu và các chức năng phụ (`features/drawer/`)

Menu bên (Drawer) cung cấp truy cập đến các chức năng quản lý tài khoản và các tiện ích khác.

-   **Tài khoản (`account_screen.dart`):** Cho phép người dùng cập nhật thông tin cá nhân (`update_profile_screen.dart`) và thay đổi mật khẩu (`change_password_screen.dart`).
-   **Cài đặt (`settings_screen.dart`):** Màn hình giữ chỗ cho các cài đặt ứng dụng trong tương lai.
-   **Trợ giúp (`help_screen.dart`):** Cung cấp một danh sách các câu hỏi thường gặp (FAQ) và thông tin liên hệ để hỗ trợ người dùng.
-   **Đăng xuất:** Cho phép người dùng đăng xuất khỏi ứng dụng.
