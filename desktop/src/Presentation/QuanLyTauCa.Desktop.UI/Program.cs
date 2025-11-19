using Avalonia;
using Avalonia.ReactiveUI;
using System;
using System.IO; // Add this for File.AppendAllText

namespace QuanLyTauCa.Desktop.UI;

sealed class Program
{
    [STAThread]
    public static void Main(string[] args)
    {
        File.AppendAllText("startup_log.txt", "Application starting...\n");
        try
        {
            BuildAvaloniaApp()
                .StartWithClassicDesktopLifetime(args);
        }
        catch (Exception ex)
        {
            File.AppendAllText("startup_log.txt", $"Unhandled exception during startup: {ex}\n");
        }
    }

    // Avalonia configuration, don't remove; also used by visual designer.
    public static AppBuilder BuildAvaloniaApp()
        => AppBuilder.Configure<App>()
            .UsePlatformDetect()
            .UseReactiveUI()
            .WithInterFont()
            .LogToTrace();
}
