using System;
using System.Globalization;
using Avalonia.Data.Converters;

namespace QuanLyTauCa.Desktop.UI.Features.Vessels.Converters
{
    /// <summary>
    /// Converter để chuyển vessel status thành text tiếng Việt
    /// </summary>
    public class VesselStatusTextConverter : IValueConverter
    {
        public object? Convert(object? value, Type targetType, object? parameter, CultureInfo culture)
        {
            if (value is not string status)
                return "Không xác định";

            return status.ToUpper() switch
            {
                "ACTIVE" => "Đang hoạt động",
                "MAINTENANCE" => "Bảo trì",
                "INACTIVE" => "Ngưng hoạt động",
                "DECOMMISSIONED" => "Đã thanh lý",
                _ => "Không xác định"
            };
        }

        public object? ConvertBack(object? value, Type targetType, object? parameter, CultureInfo culture)
        {
            throw new NotImplementedException();
        }
    }
}
