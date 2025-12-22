using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Net.Http;
using System.Threading.Tasks;
using Avalonia;
using Avalonia.Data.Converters;
using Avalonia.Media;
using Avalonia.Media.Imaging;
using Avalonia.Platform;
using QuanLyTauCa.Application.Common.Interfaces;

namespace QuanLyTauCa.Desktop.UI.Common.Converters;

/// <summary>
/// Asynchronously loads images from URLs with caching and placeholder support
/// </summary>
public class AsyncImageConverter : IValueConverter
{
    // Static cache to avoid re-downloading images when scrolling
    private static readonly Dictionary<string, Bitmap?> ImageCache = new();
    private static readonly object CacheLock = new();
    
    // Lazy-loaded placeholders
    private static Bitmap? _loadingPlaceholder;
    private static Bitmap? _errorPlaceholder;
    
    private static readonly HttpClient HttpClient = new()
    {
        Timeout = TimeSpan.FromSeconds(10)
    };

    /// <summary>
    /// Convert URL string to Bitmap asynchronously
    /// </summary>
    public object? Convert(object? value, Type targetType, object? parameter, CultureInfo culture)
    {
        if (value is not string url || string.IsNullOrWhiteSpace(url))
        {
            return GetLoadingPlaceholder();
        }

        // Check cache first (thread-safe)
        lock (CacheLock)
        {
            if (ImageCache.TryGetValue(url, out var cachedBitmap))
            {
                return cachedBitmap ?? GetErrorPlaceholder();
            }
        }

        // Start async download (don't await - return placeholder immediately)
        _ = DownloadImageAsync(url);
        
        return GetLoadingPlaceholder();
    }

    /// <summary>
    /// Not used for one-way binding
    /// </summary>
    public object ConvertBack(object? value, Type targetType, object? parameter, CultureInfo culture)
    {
        throw new NotImplementedException();
    }

    /// <summary>
    /// Download image asynchronously and cache it
    /// </summary>
    private static async Task DownloadImageAsync(string url)
    {
        try
        {
            // Download image bytes
            var imageBytes = await HttpClient.GetByteArrayAsync(url);
            
            // Create bitmap from bytes
            using var stream = new MemoryStream(imageBytes);
            var bitmap = new Bitmap(stream);

            // Cache the bitmap (thread-safe)
            lock (CacheLock)
            {
                ImageCache[url] = bitmap;
            }
        }
        catch (Exception ex)
        {
            // Log error and cache null (error state)
            Console.WriteLine($"Error downloading image from {url}: {ex.Message}");
            
            lock (CacheLock)
            {
                ImageCache[url] = null; // Mark as failed
            }
        }
    }

    /// <summary>
    /// Get or create loading placeholder (gray square with loading text)
    /// </summary>
    private static Bitmap GetLoadingPlaceholder()
    {
        if (_loadingPlaceholder != null)
            return _loadingPlaceholder;

        // Create a simple gray placeholder programmatically
        _loadingPlaceholder = CreateSolidColorBitmap(60, 60, Colors.LightGray);
        return _loadingPlaceholder;
    }

    /// <summary>
    /// Get or create error placeholder (red square with X)
    /// </summary>
    private static Bitmap GetErrorPlaceholder()
    {
        if (_errorPlaceholder != null)
            return _errorPlaceholder;

        // Create a simple red placeholder programmatically
        _errorPlaceholder = CreateSolidColorBitmap(60, 60, Colors.LightCoral);
        return _errorPlaceholder;
    }

    /// <summary>
    /// Create a solid color bitmap programmatically
    /// </summary>
    private static Bitmap CreateSolidColorBitmap(int width, int height, Color color)
    {
        // Create a WriteableBitmap and fill with solid color
        var bitmap = new WriteableBitmap(
            new Avalonia.PixelSize(width, height),
            new Avalonia.Vector(96, 96),
            Avalonia.Platform.PixelFormat.Bgra8888,
            Avalonia.Platform.AlphaFormat.Premul
        );

        using (var lockedBitmap = bitmap.Lock())
        {
            unsafe
            {
                var ptr = (uint*)lockedBitmap.Address.ToPointer();
                var pixelCount = width * height;
                
                // Convert color to BGRA format
                uint colorValue = (uint)((color.A << 24) | (color.R << 16) | (color.G << 8) | color.B);

                for (int i = 0; i < pixelCount; i++)
                {
                    ptr[i] = colorValue;
                }
            }
        }

        return bitmap;
    }

    /// <summary>
    /// Clear the image cache (call when memory is needed)
    /// </summary>
    public static void ClearCache()
    {
        lock (CacheLock)
        {
            foreach (var bitmap in ImageCache.Values)
            {
                bitmap?.Dispose();
            }
            ImageCache.Clear();
        }
    }
}
