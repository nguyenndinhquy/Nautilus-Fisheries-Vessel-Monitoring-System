using System;
using System.Collections.Generic;
using System.Globalization;
using Avalonia.Data.Converters;

namespace QuanLyTauCa.Desktop.UI.Features.Vessels.Converters;

/// <summary>
/// Returns an arrow indicator (▲/▼) when the requested column matches the current sort order.
/// </summary>
public class SortIndicatorConverter : IMultiValueConverter
{
    public object Convert(IList<object?> values, Type targetType, object? parameter, CultureInfo culture)
    {
        if (parameter is not string columnKey || values.Count < 2)
        {
            return string.Empty;
        }

        var sortColumn = values[0] as string;
        var sortDirection = values[1] as string;

        if (!string.Equals(sortColumn, columnKey, StringComparison.OrdinalIgnoreCase))
        {
            return string.Empty;
        }

        return string.Equals(sortDirection, "desc", StringComparison.OrdinalIgnoreCase) ? "▼" : "▲";
    }

    public object ConvertBack(IList<object?> values, Type targetType, object? parameter, CultureInfo culture)
    {
        throw new NotSupportedException();
    }
}
