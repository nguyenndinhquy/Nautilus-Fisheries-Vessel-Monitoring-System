using System;
using System.Collections.Generic;
using System.Globalization;
using Avalonia.Data.Converters;

namespace QuanLyTauCa.Desktop.UI.Features.Vessels.Converters;

/// <summary>
/// Returns true when the pagination button represents the current page.
/// </summary>
public class PageIsActiveConverter : IMultiValueConverter
{
    public object Convert(IList<object?> values, Type targetType, object? parameter, CultureInfo culture)
    {
        if (values.Count < 2)
        {
            return false;
        }

        var pageNumber = ParseInteger(values[0]);
        var currentPage = ParseInteger(values[1]);

        return pageNumber.HasValue && currentPage.HasValue && pageNumber.Value == currentPage.Value;
    }

    public object ConvertBack(IList<object?> values, Type targetType, object? parameter, CultureInfo culture)
    {
        throw new NotSupportedException();
    }

    private static int? ParseInteger(object? value)
    {
        return value switch
        {
            int intValue => intValue,
            long longValue => (int)longValue,
            string stringValue when int.TryParse(stringValue, out var parsed) => parsed,
            _ => null
        };
    }
}
