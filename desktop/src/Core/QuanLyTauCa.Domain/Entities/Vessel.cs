using System.Text.Json.Serialization;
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
    [JsonPropertyName("id")]
    public required string Id { get; init; }

    /// <summary>
    /// Mã số đăng ký tàu (Unique)
    /// Ví dụ: BT-98765, KG-123456
    /// </summary>
    [JsonPropertyName("vesselCode")]
    public required string VesselCode { get; set; }

    /// <summary>
    /// Tên tàu cá
    /// </summary>
    [JsonPropertyName("vesselName")]
    public string? VesselName { get; set; }

    /// <summary>
    /// ID của chủ tàu (User)
    /// </summary>
    [JsonPropertyName("ownerId")]
    public required string OwnerId { get; set; }

    /// <summary>
    /// Loại tàu
    /// </summary>
    [JsonPropertyName("vesselType")]
    public string? VesselType { get; set; }

    /// <summary>
    /// Chiều dài tàu (mét)
    /// </summary>
    [JsonPropertyName("lengthMeters")]
    public decimal? LengthMeters { get; set; }

    /// <summary>
    /// Trọng tải (tấn)
    /// </summary>
    [JsonPropertyName("grossTonnage")]
    public decimal? GrossTonnage { get; set; }

    /// <summary>
    /// Công suất động cơ (mã lực)
    /// </summary>
    [JsonPropertyName("enginePowerHp")]
    public int? EnginePowerHp { get; set; }

    /// <summary>
    /// Năm đóng tàu
    /// </summary>
    [JsonPropertyName("buildYear")]
    public int? BuildYear { get; set; }

    /// <summary>
    /// Cảng đăng ký
    /// </summary>
    [JsonPropertyName("registrationPort")]
    public string? RegistrationPort { get; set; }

    /// <summary>
    /// Số IMO (International Maritime Organization)
    /// </summary>
    [JsonPropertyName("imoNumber")]
    public string? ImoNumber { get; set; }

    /// <summary>
    /// Mã thiết bị VMS (Vessel Monitoring System)
    /// </summary>
    [JsonPropertyName("vmsDeviceId")]
    public string? VmsDeviceId { get; set; }

    /// <summary>
    /// Trạng thái hoạt động của tàu
    /// </summary>
    [JsonPropertyName("status")]
    public VesselStatus Status { get; set; } = VesselStatus.Active;

    /// <summary>
    /// Thời điểm tạo bản ghi
    /// </summary>
    [JsonPropertyName("createdAt")]
    public DateTime CreatedAt { get; init; }

    /// <summary>
    /// Thời điểm cập nhật bản ghi lần cuối
    /// </summary>
    [JsonPropertyName("updatedAt")]
    public DateTime UpdatedAt { get; set; }

    /// <summary>
    /// Thời điểm xóa mềm (nếu có)
    /// </summary>
    [JsonPropertyName("deletedAt")]
    public DateTime? DeletedAt { get; set; }
}
