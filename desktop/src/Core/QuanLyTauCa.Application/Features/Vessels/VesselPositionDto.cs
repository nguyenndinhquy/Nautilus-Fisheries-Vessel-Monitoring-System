using QuanLyTauCa.Domain.Enums;

namespace QuanLyTauCa.Application.Features.Vessels;

/// <summary>
/// DTO cho vị trí tàu kèm thông tin vessel
/// Sử dụng để hiển thị trên bản đồ
/// </summary>
public class VesselPositionDto
{
    /// <summary>
    /// ID của vessel
    /// </summary>
    public required string VesselId { get; set; }

    /// <summary>
    /// Mã số đăng ký tàu
    /// </summary>
    public required string VesselCode { get; set; }

    /// <summary>
    /// Tên tàu
    /// </summary>
    public string? VesselName { get; set; }

    /// <summary>
    /// Loại tàu
    /// </summary>
    public string? VesselType { get; set; }

    /// <summary>
    /// Vĩ độ
    /// </summary>
    public required double Latitude { get; set; }

    /// <summary>
    /// Kinh độ
    /// </summary>
    public required double Longitude { get; set; }

    /// <summary>
    /// ID của chuyến đi (nếu có)
    /// </summary>
    public string? TripId { get; set; }

    /// <summary>
    /// Độ chính xác GPS (mét)
    /// </summary>
    public decimal? GpsAccuracyMeters { get; set; }

    /// <summary>
    /// Tốc độ (knots)
    /// </summary>
    public decimal? SpeedKnots { get; set; }

    /// <summary>
    /// Hướng di chuyển (độ)
    /// </summary>
    public int? HeadingDegrees { get; set; }

    /// <summary>
    /// Chất lượng tín hiệu
    /// </summary>
    public int? SignalQuality { get; set; }

    /// <summary>
    /// Trạng thái VMS
    /// </summary>
    public VmsDeviceStatus DeviceStatus { get; set; }

    /// <summary>
    /// Thời điểm ghi nhận vị trí
    /// </summary>
    public required DateTime Timestamp { get; set; }

    /// <summary>
    /// Tên chủ tàu (optional)
    /// </summary>
    public string? OwnerName { get; set; }
}
