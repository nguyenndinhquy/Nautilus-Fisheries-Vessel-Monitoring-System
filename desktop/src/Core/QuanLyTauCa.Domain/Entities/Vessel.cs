using QuanLyTauCa.Domain.Enums;

namespace QuanLyTauCa.Domain.Entities;

/// <summary>
/// Entity Vessel - Đại diện cho thông tin tàu cá
/// Đồng bộ với model Vessel trong database (Prisma schema)
/// </summary>
public class Vessel
{
    /// <summary>
    /// ID duy nhất của tàu (UUID)
    /// </summary>
    public required string Id { get; init; }

    /// <summary>
    /// Mã số đăng ký tàu (Unique)
    /// Ví dụ: BT-98765, KG-123456
    /// </summary>
    public required string VesselCode { get; set; }

    /// <summary>
    /// Tên tàu cá
    /// </summary>
    public string? VesselName { get; set; }

    /// <summary>
    /// ID của chủ tàu (User)
    /// </summary>
    public required string OwnerId { get; set; }

    /// <summary>
    /// Loại tàu
    /// </summary>
    public string? VesselType { get; set; }

    /// <summary>
    /// Chiều dài tàu (mét)
    /// </summary>
    public decimal? LengthMeters { get; set; }

    /// <summary>
    /// Trọng tải (tấn)
    /// </summary>
    public decimal? GrossTonnage { get; set; }

    /// <summary>
    /// Công suất động cơ (mã lực)
    /// </summary>
    public int? EnginePowerHp { get; set; }

    /// <summary>
    /// Năm đóng tàu
    /// </summary>
    public int? BuildYear { get; set; }

    /// <summary>
    /// Cảng đăng ký
    /// </summary>
    public string? RegistrationPort { get; set; }

    /// <summary>
    /// Số IMO (International Maritime Organization)
    /// </summary>
    public string? ImoNumber { get; set; }

    /// <summary>
    /// Mã thiết bị VMS (Vessel Monitoring System)
    /// </summary>
    public string? VmsDeviceId { get; set; }

    /// <summary>
    /// Trạng thái hoạt động của tàu
    /// </summary>
    public VesselStatus Status { get; set; } = VesselStatus.Active;

    /// <summary>
    /// Thời điểm tạo bản ghi
    /// </summary>
    public DateTime CreatedAt { get; init; }

    /// <summary>
    /// Thời điểm cập nhật bản ghi lần cuối
    /// </summary>
    public DateTime UpdatedAt { get; set; }

    /// <summary>
    /// Thời điểm xóa mềm (nếu có)
    /// </summary>
    public DateTime? DeletedAt { get; set; }
}
