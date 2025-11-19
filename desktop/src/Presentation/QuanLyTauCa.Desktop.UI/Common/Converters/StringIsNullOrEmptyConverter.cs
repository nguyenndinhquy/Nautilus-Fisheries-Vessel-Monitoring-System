using System;
using System.Globalization;
using Avalonia.Data.Converters;

namespace QuanLyTauCa.Desktop.UI.Common.Converters
{
    public class StringIsNullOrEmptyConverter : IValueConverter
    {
        public bool Invert { get; set; }

        public object? Convert(object? value, Type targetType, object? parameter, CultureInfo culture)
        {
            if (value is string s)
            {
                var result = string.IsNullOrEmpty(s);
                return Invert ? !result : result;
            }
            return Invert; // Default to true if value is not a string and Invert is true
        }

        public object? ConvertBack(object? value, Type targetType, object? parameter, CultureInfo culture)
        {
            throw new NotImplementedException();
        }
    }
}