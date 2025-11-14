using System;
using System.Globalization;
using Avalonia.Data.Converters;
using Avalonia.Media;

namespace QuanLyTauCa.Desktop.UI.Features.Vessels.Converters
{
    /// <summary>
    /// Converter để chuyển vessel status thành màu sắc
    /// </summary>
    public class VesselStatusColorConverter : IValueConverter
    {
        public object? Convert(object? value, Type targetType, object? parameter, CultureInfo culture)
        {
            if (value is not string status)
                return new SolidColorBrush(Color.Parse("#9CA3AF")); // Gray default

            return status.ToUpper() switch
            {
                "ACTIVE" => new SolidColorBrush(Color.Parse("#22C55E")),        // Green
                "MAINTENANCE" => new SolidColorBrush(Color.Parse("#F97316")),   // Orange
                "INACTIVE" => new SolidColorBrush(Color.Parse("#6B7280")),      // Gray
                "DECOMMISSIONED" => new SolidColorBrush(Color.Parse("#EF4444")), // Red
                _ => new SolidColorBrush(Color.Parse("#9CA3AF"))                 // Light Gray
            };
        }

        public object? ConvertBack(object? value, Type targetType, object? parameter, CultureInfo culture)
        {
            throw new NotImplementedException();
        }
    }
}
