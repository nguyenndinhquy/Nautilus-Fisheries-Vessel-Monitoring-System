namespace QuanLyTauCa.Application.Common.Models;

/// <summary>
/// Generic response wrapper cho các API trả về thành công/thất bại cùng thông điệp.
/// </summary>
public class GenericApiResponse
{
    /// <summary>
    /// Trạng thái thành công của request.
    /// </summary>
    public bool Success { get; set; }

    /// <summary>
    /// Thông điệp mô tả kết quả.
    /// </summary>
    public string? Message { get; set; }
}
