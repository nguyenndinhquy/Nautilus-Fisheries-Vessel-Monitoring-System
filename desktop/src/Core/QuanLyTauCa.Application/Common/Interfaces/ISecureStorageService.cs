namespace QuanLyTauCa.Application.Common.Interfaces;

/// <summary>
/// Interface cho Secure Storage Service
/// Sử dụng để lưu trữ dữ liệu nhạy cảm (như Refresh Token) một cách an toàn
/// Triển khai trong Infrastructure layer với DPAPI (Windows) hoặc Keychain (macOS)
/// </summary>
public interface ISecureStorageService
{
    /// <summary>
    /// Lưu trữ giá trị một cách an toàn
    /// </summary>
    /// <param name="key">Key để truy xuất sau này</param>
    /// <param name="value">Giá trị cần lưu</param>
    Task SaveAsync(string key, string value);

    /// <summary>
    /// Lấy giá trị đã lưu trữ
    /// </summary>
    /// <param name="key">Key đã dùng khi lưu</param>
    /// <returns>Giá trị đã lưu, hoặc null nếu không tìm thấy</returns>
    Task<string?> GetAsync(string key);

    /// <summary>
    /// Xóa giá trị đã lưu trữ
    /// </summary>
    /// <param name="key">Key của giá trị cần xóa</param>
    Task RemoveAsync(string key);

    /// <summary>
    /// Xóa toàn bộ dữ liệu đã lưu trữ
    /// </summary>
    Task ClearAllAsync();
}
