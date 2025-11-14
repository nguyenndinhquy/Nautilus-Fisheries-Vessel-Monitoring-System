namespace QuanLyTauCa.Application.Common.Models;

/// <summary>
/// Response trả về thông tin hồ sơ người dùng.
/// </summary>
public class UserProfileResponse
{
    public bool Success { get; set; }
    public UserProfileData? Data { get; set; }
    public string? Message { get; set; }
}

/// <summary>
/// Dữ liệu hồ sơ người dùng hiện tại.
/// </summary>
public class UserProfileData
{
    public string? UserId { get; set; }
    public string? Username { get; set; }
    public string? Email { get; set; }
    public string? Phone { get; set; }
    public string? FullName { get; set; }
    public string? AvatarUrl { get; set; }
    public string? Role { get; set; }
}

/// <summary>
/// Payload gửi lên server khi cập nhật hồ sơ người dùng.
/// </summary>
public class UpdateUserProfileRequest
{
    public string? FullName { get; set; }
    public string? Email { get; set; }
    public string? Phone { get; set; }
}

/// <summary>
/// Kết quả sau khi tải lên ảnh đại diện.
/// </summary>
public class AvatarUploadResponse
{
    public bool Success { get; set; }
    public AvatarUploadData? Data { get; set; }
    public string? Message { get; set; }
}

/// <summary>
/// Thông tin ảnh đại diện mới.
/// </summary>
public class AvatarUploadData
{
    public string? AvatarUrl { get; set; }
}
