using System;
using QuanLyTauCa.Application.Features.Vessels;
using QuanLyTauCa.Domain.Enums;

namespace QuanLyTauCa.Desktop.UI.Features.MonitoringAndMap.Models;

/// <summary>
/// Model cho vessel marker trên UI
/// </summary>
public class VesselMarkerModel
{
    /// <summary>
    /// ID của vessel
    /// </summary>
    public required string VesselId { get; set; }

    /// <summary>
    /// Mã số đăng ký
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
    public double Latitude { get; set; }

    /// <summary>
    /// Kinh độ
    /// </summary>
    public double Longitude { get; set; }

    /// <summary>
    /// Tốc độ (knots)
    /// </summary>
    public decimal? SpeedKnots { get; set; }

    /// <summary>
    /// Hướng di chuyển (độ)
    /// </summary>
    public int? HeadingDegrees { get; set; }

    /// <summary>
    /// Trạng thái VMS
    /// </summary>
    public VmsDeviceStatus DeviceStatus { get; set; }



    /// <summary>
    /// Thời gian ghi nhận
    /// </summary>
    public DateTime Timestamp { get; set; }

    /// <summary>
    /// Chủ tàu
    /// </summary>
    public string? OwnerName { get; set; }

    /// <summary>
    /// Marker có được chọn không
    /// </summary>
    public bool IsSelected { get; set; }

    /// <summary>
    /// Màu marker (HEX)
    /// </summary>
    public string MarkerColor { get; set; } = "#3388FF";

    /// <summary>
    /// Factory method tạo từ DTO
    /// </summary>
    public static VesselMarkerModel FromDto(VesselPositionDto dto)
    {
        return new VesselMarkerModel
        {
            VesselId = dto.VesselId,
            VesselCode = dto.VesselCode,
            VesselName = dto.VesselName,
            VesselType = dto.VesselType,
            Latitude = dto.Latitude,
            Longitude = dto.Longitude,
            SpeedKnots = dto.SpeedKnots,
            HeadingDegrees = dto.HeadingDegrees,
            DeviceStatus = dto.DeviceStatus,
            Timestamp = dto.Timestamp,
            OwnerName = dto.OwnerName,
            MarkerColor = Converters.VmsStatusColorConverter.StatusToHex(dto.DeviceStatus)
        };
    }
}
