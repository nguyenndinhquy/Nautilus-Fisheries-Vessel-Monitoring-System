using System;
using System.Globalization;
using Avalonia.Data.Converters;

namespace QuanLyTauCa.Desktop.UI.Features.Auth;

public class PasswordStrengthTextConverter : IValueConverter
{
    public object? Convert(object? value, Type targetType, object? parameter, CultureInfo culture)
    {
        if (value is not int strength)
            return "Độ mạnh: Rất yếu";

        return strength switch
        {
            0 => "Độ mạnh: Rất yếu",
            1 => "Độ mạnh: Yếu",
            2 => "Độ mạnh: Trung bình",
            3 => "Độ mạnh: Mạnh",
            4 => "Độ mạnh: Rất mạnh",
            _ => "Độ mạnh: Rất yếu"
        };
    }

    public object? ConvertBack(object? value, Type targetType, object? parameter, CultureInfo culture)
    {
        throw new NotImplementedException();
    }
}
