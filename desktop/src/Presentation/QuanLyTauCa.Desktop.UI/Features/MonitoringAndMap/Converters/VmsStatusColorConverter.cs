using Avalonia.Media;
using QuanLyTauCa.Domain.Enums;

namespace QuanLyTauCa.Desktop.UI.Features.MonitoringAndMap.Converters;

/// <summary>
/// Converter chuyển trạng thái VMS sang màu hiển thị
/// </summary>
public static class VmsStatusColorConverter
{
    /// <summary>
    /// Chuyển status sang màu brush
    /// </summary>
    public static IBrush StatusToBrush(VmsDeviceStatus status)
    {
        return status switch
        {
            VmsDeviceStatus.Online => new SolidColorBrush(Color.Parse("#4CAF50")), // Green
            VmsDeviceStatus.Offline => new SolidColorBrush(Color.Parse("#F44336")), // Red
            VmsDeviceStatus.LostGPS => new SolidColorBrush(Color.Parse("#FFC107")), // Yellow
            VmsDeviceStatus.LowBattery => new SolidColorBrush(Color.Parse("#FF9800")), // Orange
            _ => new SolidColorBrush(Color.Parse("#9E9E9E")) // Gray (unknown)
        };
    }

    /// <summary>
    /// Chuyển status sang HEX color string
    /// </summary>
    public static string StatusToHex(VmsDeviceStatus status)
    {
        return status switch
        {
            VmsDeviceStatus.Online => "#4CAF50",
            VmsDeviceStatus.Offline => "#F44336",
            VmsDeviceStatus.LostGPS => "#FFC107",
            VmsDeviceStatus.LowBattery => "#FF9800",
            _ => "#9E9E9E"
        };
    }

    /// <summary>
    /// Chuyển status sang text hiển thị tiếng Việt
    /// </summary>
    public static string StatusToText(VmsDeviceStatus status)
    {
        return status switch
        {
            VmsDeviceStatus.Online => "Đang hoạt động",
            VmsDeviceStatus.Offline => "Mất kết nối",
            VmsDeviceStatus.LostGPS => "Mất GPS",
            VmsDeviceStatus.LowBattery => "Pin yếu",
            _ => "Không xác định"
        };
    }
}
