using QuanLyTauCa.Domain.Entities;

namespace QuanLyTauCa.Application.Features.Vessels;

/// <summary>
/// DTO cho vùng giám sát (Geofence)
/// </summary>
public class GeofenceDto
{
    /// <summary>
    /// ID của vùng
    /// </summary>
    public required string Id { get; set; }

    /// <summary>
    /// Tên vùng
    /// </summary>
    public required string Name { get; set; }

    /// <summary>
    /// Loại vùng
    /// </summary>
    public required GeofenceType Type { get; set; }

    /// <summary>
    /// Mô tả
    /// </summary>
    public string? Description { get; set; }

    /// <summary>
    /// Danh sách tọa độ polygon
    /// </summary>
    public required List<GeoCoordinate> Coordinates { get; set; }

    /// <summary>
    /// Màu hiển thị (HEX)
    /// </summary>
    public required string Color { get; set; }

    /// <summary>
    /// Độ trong suốt
    /// </summary>
    public double Opacity { get; set; }

    /// <summary>
    /// Có đang kích hoạt không
    /// </summary>
    public bool IsActive { get; set; }
}
