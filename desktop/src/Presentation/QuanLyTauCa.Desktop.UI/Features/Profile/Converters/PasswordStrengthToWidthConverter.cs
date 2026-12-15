using System;
using System.Globalization;
using Avalonia.Data.Converters;

namespace QuanLyTauCa.Desktop.UI.Features.Profile.Converters;

/// <summary>
/// Chuyển đổi mô tả độ mạnh mật khẩu sang chiều rộng thanh hiển thị.
/// </summary>
public sealed class PasswordStrengthToWidthConverter : IValueConverter
{
    private const double WeakWidth = 120d;
    private const double MediumWidth = 220d;
    private const double StrongWidth = 400d;

    public object? Convert(object? value, Type targetType, object? parameter, CultureInfo culture)
    {
        if (value is not string strength || string.IsNullOrWhiteSpace(strength))
        {
            return 0d;
        }

        return strength.Trim().ToLowerInvariant() switch
        {
            "yếu" => WeakWidth,
            "trung bình" => MediumWidth,
            "mạnh" => StrongWidth,
            _ => 0d
        };
    }

    public object? ConvertBack(object? value, Type targetType, object? parameter, CultureInfo culture)
    {
        throw new NotSupportedException("PasswordStrengthToWidthConverter only supports one-way conversion.");
    }
}
