using System.IO;
using QuanLyTauCa.Application.Common.Models;

namespace QuanLyTauCa.Application.Common.Interfaces;

/// <summary>
/// Interface cho HTTP API Client
/// Sử dụng để gọi các REST API của backend
/// Triển khai trong Infrastructure layer với Polly retry logic và auto-refresh token
/// </summary>
public interface IApiClient
{
    /// <summary>
    /// Đặt Access Token cho các request tiếp theo
    /// </summary>
    /// <param name="token">Access token</param>
    void SetAccessToken(string? token);

    /// <summary>
    /// Thực hiện GET request và deserialize response thành type T
    /// </summary>
    /// <typeparam name="T">Kiểu dữ liệu trả về</typeparam>
    /// <param name="endpoint">Endpoint API (ví dụ: "api/vessels")</param>
    /// <param name="cancellationToken">Token để hủy request</param>
    /// <returns>Dữ liệu đã deserialize</returns>
    Task<T> GetAsync<T>(string endpoint, CancellationToken cancellationToken = default);

    /// <summary>
    /// Thực hiện POST request với payload và deserialize response thành type T
    /// </summary>
    /// <typeparam name="T">Kiểu dữ liệu trả về</typeparam>
    /// <param name="endpoint">Endpoint API</param>
    /// <param name="data">Payload gửi đi</param>
    /// <param name="cancellationToken">Token để hủy request</param>
    /// <returns>Dữ liệu đã deserialize</returns>
    Task<T> PostAsync<T>(string endpoint, object data, CancellationToken cancellationToken = default);

    /// <summary>
    /// Thực hiện PUT request để cập nhật dữ liệu
    /// </summary>
    /// <typeparam name="T">Kiểu dữ liệu trả về</typeparam>
    /// <param name="endpoint">Endpoint API</param>
    /// <param name="data">Payload gửi đi</param>
    /// <param name="cancellationToken">Token để hủy request</param>
    /// <returns>Dữ liệu đã deserialize</returns>
    Task<T> PutAsync<T>(string endpoint, object data, CancellationToken cancellationToken = default);

    /// <summary>
    /// Thực hiện DELETE request
    /// </summary>
    /// <param name="endpoint">Endpoint API</param>
    /// <param name="cancellationToken">Token để hủy request</param>
    Task DeleteAsync(string endpoint, CancellationToken cancellationToken = default);

    /// <summary>
    /// Đăng ký tài khoản mới
    /// </summary>
    /// <param name="registerDto">Thông tin đăng ký</param>
    /// <param name="cancellationToken">Token để hủy request</param>
    /// <returns>Thông tin user và tokens sau khi đăng ký thành công</returns>
    Task<T> RegisterAsync<T>(object registerDto, string endpoint = "api/auth/register", CancellationToken cancellationToken = default);

    /// <summary>
    /// Kiểm tra username đã tồn tại chưa
    /// </summary>
    /// <param name="username">Username cần kiểm tra</param>
    /// <param name="cancellationToken">Token để hủy request</param>
    /// <returns>True nếu username đã tồn tại, False nếu chưa</returns>
    Task<bool> CheckUsernameExistsAsync(string username, CancellationToken cancellationToken = default);

    /// <summary>
    /// Kiểm tra email đã tồn tại chưa
    /// </summary>
    /// <param name="email">Email cần kiểm tra</param>
    /// <param name="cancellationToken">Token để hủy request</param>
    /// <returns>True nếu email đã tồn tại, False nếu chưa</returns>
    Task<bool> CheckEmailExistsAsync(string email, CancellationToken cancellationToken = default);

    /// <summary>
    /// Lấy danh sách tàu cá với phân trang, tìm kiếm và lọc
    /// </summary>
    /// <param name="queryParams">Tham số truy vấn (page, limit, search, status, vesselType, sortBy, sortOrder)</param>
    /// <param name="cancellationToken">Token để hủy request</param>
    /// <returns>Danh sách tàu cá và thông tin phân trang</returns>
    Task<T> GetVesselsAsync<T>(object queryParams, CancellationToken cancellationToken = default);

    /// <summary>
    /// Lấy thông tin chi tiết tàu cá theo ID
    /// </summary>
    /// <param name="vesselId">ID của tàu cá</param>
    /// <param name="cancellationToken">Token để hủy request</param>
    /// <returns>Thông tin chi tiết tàu cá</returns>
    Task<T> GetVesselByIdAsync<T>(string vesselId, CancellationToken cancellationToken = default);

    /// <summary>
    /// Đổi mật khẩu người dùng hiện tại
    /// </summary>
    /// <param name="currentPassword">Mật khẩu hiện tại</param>
    /// <param name="newPassword">Mật khẩu mới</param>
    /// <param name="cancellationToken">Token để hủy request</param>
    /// <returns>Thông tin phản hồi từ API</returns>
    Task<GenericApiResponse> ChangePasswordAsync(
        string currentPassword,
        string newPassword,
        CancellationToken cancellationToken = default);

    /// <summary>
    /// Lấy thông tin hồ sơ người dùng hiện tại
    /// </summary>
    Task<UserProfileResponse> GetCurrentUserProfileAsync(CancellationToken cancellationToken = default);

    /// <summary>
    /// Cập nhật thông tin hồ sơ người dùng hiện tại
    /// </summary>
    Task<UserProfileResponse> UpdateUserProfileAsync(
        UpdateUserProfileRequest request,
        CancellationToken cancellationToken = default);

    /// <summary>
    /// Tải lên ảnh đại diện cho người dùng hiện tại
    /// </summary>
    Task<AvatarUploadResponse> UploadAvatarAsync(
        Stream avatarStream,
        string fileName,
        CancellationToken cancellationToken = default);

    Task<ManagedUserListResponse> GetManagedUsersAsync(
        AdminUserQueryParameters query,
        CancellationToken cancellationToken = default);

    Task<ManagedUserResponse> CreateManagedUserAsync(
        CreateManagedUserRequest request,
        CancellationToken cancellationToken = default);

    Task<ManagedUserResponse> UpdateManagedUserAsync(
        string userId,
        UpdateManagedUserRequest request,
        CancellationToken cancellationToken = default);

    Task<ManagedUserPasswordResponse> ResetManagedUserPasswordAsync(
        string userId,
        CancellationToken cancellationToken = default);

    Task<ManagedUserResponse> UpdateManagedUserStatusAsync(
        string userId,
        UpdateManagedUserStatusRequest request,
        CancellationToken cancellationToken = default);

    Task DeleteManagedUserAsync(
        string userId,
        CancellationToken cancellationToken = default);

    /// <summary>
    /// Lấy vị trí hiện tại của một tàu cá từ VMS tracking
    /// </summary>
    /// <param name="vesselId">ID của tàu cá</param>
    /// <param name="cancellationToken">Token để hủy request</param>
    /// <returns>Vị trí hiện tại của tàu</returns>
    Task<T> GetVesselTrackingCurrentAsync<T>(string vesselId, CancellationToken cancellationToken = default);

    /// <summary>
    /// Lấy vị trí hiện tại của tất cả tàu cá đang hoạt động
    /// </summary>
    /// <param name="cancellationToken">Token để hủy request</param>
    /// <returns>Danh sách vị trí tàu</returns>
    Task<T> GetAllVesselsTrackingAsync<T>(CancellationToken cancellationToken = default);

    /// <summary>
    /// Lấy danh sách các vùng geofence (ranh giới)
    /// </summary>
    /// <param name="isActive">Lọc theo trạng thái active</param>
    /// <param name="cancellationToken">Token để hủy request</param>
    /// <returns>Danh sách geofence zones</returns>
    Task<T> GetGeofenceZonesAsync<T>(bool? isActive = true, CancellationToken cancellationToken = default);

    // Trip Management
    /// <summary>
    /// Lấy danh sách chuyến đi với filtering và pagination
    /// GET /api/trips/planning
    /// </summary>
    Task<T> GetTripsAsync<T>(object queryParams, CancellationToken cancellationToken = default);

    /// <summary>
    /// Lấy thông tin chi tiết một chuyến đi
    /// GET /api/trips/planning/:id
    /// </summary>
    Task<T> GetTripByIdAsync<T>(string tripId, CancellationToken cancellationToken = default);

    /// <summary>
    /// Phê duyệt chuyến đi (Government role only)
    /// PATCH /api/trips/planning/:id/approve
    /// </summary>
    Task<T> ApproveTripAsync<T>(string tripId, object payload, CancellationToken cancellationToken = default);

    /// <summary>
    /// Từ chối chuyến đi (Government role only)
    /// PATCH /api/trips/planning/:id/reject
    /// </summary>
    Task<T> RejectTripAsync<T>(string tripId, object payload, CancellationToken cancellationToken = default);

    /// <summary>
    /// Lấy danh sách fishing logs của một chuyến đi
    /// GET /api/trips/fishing-logs/trip/:tripId
    /// </summary>
    Task<T> GetTripFishingLogsAsync<T>(string tripId, CancellationToken cancellationToken = default);

    /// <summary>
    /// Nộp chuyến đi để chờ phê duyệt (Captain role only)
    /// PATCH /api/trips/planning/:id/submit
    /// </summary>
    Task<T> SubmitTripForApprovalAsync<T>(string tripId, CancellationToken cancellationToken = default);

    /// <summary>
    /// Bắt đầu chuyến đi (Captain role only)
    /// PATCH /api/trips/planning/:id/start
    /// </summary>
    Task<T> StartTripAsync<T>(string tripId, CancellationToken cancellationToken = default);

    /// <summary>
    /// Hoàn thành chuyến đi (Captain role only)
    /// PATCH /api/trips/planning/:id/complete
    /// </summary>
    Task<T> CompleteTripAsync<T>(string tripId, CancellationToken cancellationToken = default);

    /// <summary>
    /// Lấy danh sách crew members của một chuyến đi
    /// GET /api/trips/planning/:id/crew
    /// </summary>
    Task<T> GetTripCrewAsync<T>(string tripId, CancellationToken cancellationToken = default);
}
