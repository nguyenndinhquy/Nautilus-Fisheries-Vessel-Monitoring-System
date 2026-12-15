using System.Text.Json.Serialization;
using QuanLyTauCa.Domain.Enums;

namespace QuanLyTauCa.Domain.Entities;

/// <summary>
/// Entity VesselPosition - Lưu vị trí GPS của tàu từ thiết bị VMS
/// Dữ liệu này được cập nhật theo chu kỳ từ thiết bị VMS
/// </summary>
public class VesselPosition
{
    /// <summary>
    /// ID duy nhất của bản ghi vị trí
    /// </summary>
    [JsonPropertyName("id")]
    public required string Id { get; init; }

    /// <summary>
    /// ID của tàu (Foreign key đến Vessel)
    /// </summary>
    [JsonPropertyName("vesselId")]
    public required string VesselId { get; set; }

    /// <summary>
    /// Vĩ độ (Latitude) - Khoảng từ -90 đến 90
    /// </summary>
    [JsonPropertyName("latitude")]
    public required double Latitude { get; set; }

    /// <summary>
    /// Kinh độ (Longitude) - Khoảng từ -180 đến 180
    /// </summary>
    [JsonPropertyName("longitude")]
    public required double Longitude { get; set; }

    /// <summary>
    /// ID của chuyến đi (nếu có)
    /// </summary>
    [JsonPropertyName("trip_id")]
    public string? TripId { get; set; }

    /// <summary>
    /// Độ chính xác GPS (mét)
    /// </summary>
    [JsonPropertyName("gps_accuracy_meters")]
    public decimal? GpsAccuracyMeters { get; set; }

    /// <summary>
    /// Tốc độ di chuyển (knots - hải lý/giờ)
    /// </summary>
    [JsonPropertyName("speed_knots")]
    public decimal? SpeedKnots { get; set; }

    /// <summary>
    /// Hướng di chuyển (độ, 0-360)
    /// 0 = Bắc, 90 = Đông, 180 = Nam, 270 = Tây
    /// </summary>
    [JsonPropertyName("heading_degrees")]
    public int? HeadingDegrees { get; set; }

    /// <summary>
    /// Chất lượng tín hiệu (0-100%)
    /// </summary>
    [JsonPropertyName("signal_quality")]
    public int? SignalQuality { get; set; }

    /// <summary>
    /// Trạng thái thiết bị VMS
    /// </summary>
    [JsonPropertyName("device_status")]
    public VmsDeviceStatus DeviceStatus { get; set; } = VmsDeviceStatus.Online;

    /// <summary>
    /// Thời điểm ghi nhận vị trí từ thiết bị GPS
    /// </summary>
    [JsonPropertyName("timestamp")]
    public required DateTime Timestamp { get; set; }

    /// <summary>
    /// Thời điểm tạo bản ghi
    /// </summary>
    [JsonPropertyName("createdAt")]
    public DateTime CreatedAt { get; init; }
}
