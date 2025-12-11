using System.Text.Json.Serialization;

namespace QuanLyTauCa.Domain.Entities;

/// <summary>
/// Entity GeofenceArea - Vùng giám sát trên bản đồ
/// Sử dụng để cảnh báo khi tàu ra/vào vùng cấm, vùng đánh bắt, ranh giới
/// </summary>
public class GeofenceArea
{
    /// <summary>
    /// ID duy nhất của vùng
    /// </summary>
    [JsonPropertyName("id")]
    public required string Id { get; init; }

    /// <summary>
    /// Tên vùng (VD: "Vùng cấm đánh bắt Hoàng Sa", "Vùng đánh bắt hải sản Bình Thuận")
    /// </summary>
    [JsonPropertyName("name")]
    public required string Name { get; set; }

    /// <summary>
    /// Loại vùng
    /// </summary>
    [JsonPropertyName("type")]
    public required GeofenceType Type { get; set; }

    /// <summary>
    /// Mô tả chi tiết về vùng
    /// </summary>
    [JsonPropertyName("description")]
    public string? Description { get; set; }

    /// <summary>
    /// Danh sách tọa độ tạo thành đường biên vùng (Polygon)
    /// Format: [[lng1, lat1], [lng2, lat2], ...]
    /// </summary>
    [JsonPropertyName("coordinates")]
    public required List<GeoCoordinate> Coordinates { get; set; }

    /// <summary>
    /// Màu hiển thị trên bản đồ (HEX format: #RRGGBB)
    /// </summary>
    [JsonPropertyName("color")]
    public string Color { get; set; } = "#3388FF";

    /// <summary>
    /// Độ trong suốt (0.0 - 1.0)
    /// </summary>
    [JsonPropertyName("opacity")]
    public double Opacity { get; set; } = 0.3;

    /// <summary>
    /// Vùng có đang được kích hoạt không
    /// </summary>
    [JsonPropertyName("isActive")]
    public bool IsActive { get; set; } = true;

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
}

/// <summary>
/// Loại vùng giám sát
/// </summary>
public enum GeofenceType
{
    /// <summary>
    /// Vùng đánh bắt được phép
    /// </summary>
    FishingZone = 0,

    /// <summary>
    /// Vùng cấm đánh bắt
    /// </summary>
    ProhibitedZone = 1,

    /// <summary>
    /// Ranh giới biển
    /// </summary>
    MaritimeBorder = 2,

    /// <summary>
    /// Vùng cảnh báo (sóng to, bão, ...)
    /// </summary>
    WarningZone = 3
}

/// <summary>
/// Tọa độ GPS
/// </summary>
public class GeoCoordinate
{
    /// <summary>
    /// Kinh độ (Longitude)
    /// </summary>
    [JsonPropertyName("longitude")]
    public required double Longitude { get; set; }

    /// <summary>
    /// Vĩ độ (Latitude)
    /// </summary>
    [JsonPropertyName("latitude")]
    public required double Latitude { get; set; }
}
