using QuanLyTauCa.Domain.Enums;

namespace QuanLyTauCa.Application.Features.Vessels;

/// <summary>
/// Data Transfer Object cho Vessel
/// Sử dụng để truyền dữ liệu giữa các layers và từ API
/// </summary>
public class VesselDto
{
    /// <summary>
    /// ID duy nhất của tàu
    /// </summary>
    public required string Id { get; init; }

    /// <summary>
    /// Mã số đăng ký tàu
    /// </summary>
    public required string VesselCode { get; init; }

    /// <summary>
    /// Tên tàu cá
    /// </summary>
    public string? VesselName { get; init; }

    /// <summary>
    /// ID của chủ tàu
    /// </summary>
    public required string OwnerId { get; init; }

    /// <summary>
    /// Tên chủ tàu (có thể được join từ bảng User)
    /// </summary>
    public string? OwnerName { get; init; }

    /// <summary>
    /// Loại tàu
    /// </summary>
    public string? VesselType { get; init; }

    /// <summary>
    /// Chiều dài tàu (mét)
    /// </summary>
    public decimal? LengthMeters { get; init; }

    /// <summary>
    /// Trọng tải (tấn)
    /// </summary>
    public decimal? GrossTonnage { get; init; }

    /// <summary>
    /// Công suất động cơ (mã lực)
    /// </summary>
    public int? EnginePowerHp { get; init; }

    /// <summary>
    /// Năm đóng tàu
    /// </summary>
    public int? BuildYear { get; init; }

    /// <summary>
    /// Cảng đăng ký
    /// </summary>
    public string? RegistrationPort { get; init; }

    /// <summary>
    /// Số IMO
    /// </summary>
    public string? ImoNumber { get; init; }

    /// <summary>
    /// Mã thiết bị VMS
    /// </summary>
    public string? VmsDeviceId { get; init; }

    /// <summary>
    /// Trạng thái hoạt động của tàu
    /// </summary>
    public VesselStatus Status { get; init; }

    /// <summary>
    /// Trạng thái dạng text (để hiển thị trong UI)
    /// </summary>
    public string StatusText => Status switch
    {
        VesselStatus.Active => "Đang hoạt động",
        VesselStatus.Inactive => "Tạm ngưng",
        VesselStatus.Maintenance => "Đang bảo trì",
        VesselStatus.Decommissioned => "Ngừng hoạt động",
        _ => "Không xác định"
    };

    /// <summary>
    /// Thời điểm tạo bản ghi
    /// </summary>
    public DateTime CreatedAt { get; init; }

    /// <summary>
    /// Thời điểm cập nhật bản ghi lần cuối
    /// </summary>
    public DateTime UpdatedAt { get; init; }
}
