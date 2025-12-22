using Avalonia.Data.Converters;
using Avalonia.Media;
using System;
using System.Globalization;

namespace QuanLyTauCa.Desktop.UI.Common.Converters
{
    public class StatusColorConverter : IValueConverter
    {
        public object? Convert(object? value, Type targetType, object? parameter, CultureInfo culture)
        {
            if (value is string status)
            {
                return status.ToUpperInvariant() switch
                {
                    "ACTIVE" => new SolidColorBrush(Color.Parse("#4CAF50")),      // Green
                    "ONLINE" => new SolidColorBrush(Color.Parse("#4CAF50")),      // Green
                    "MAINTENANCE" => new SolidColorBrush(Color.Parse("#FF9800")), // Orange
                    "INACTIVE" => new SolidColorBrush(Color.Parse("#9E9E9E")),    // Gray
                    "OFFLINE" => new SolidColorBrush(Color.Parse("#9E9E9E")),     // Gray
                    "DECOMMISSIONED" => new SolidColorBrush(Color.Parse("#F44336")), // Red
                    _ => new SolidColorBrush(Color.Parse("#2196F3")) // Blue (default)
                };
            }

            return new SolidColorBrush(Color.Parse("#2196F3")); // Blue (fallback)
        }

        public object? ConvertBack(object? value, Type targetType, object? parameter, CultureInfo culture)
        {
            throw new NotImplementedException();
        }
    }
}
