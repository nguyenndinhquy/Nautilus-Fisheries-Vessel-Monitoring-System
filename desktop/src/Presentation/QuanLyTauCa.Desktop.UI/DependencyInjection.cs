using System;
using Microsoft.Extensions.DependencyInjection;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Features.Vessels;
using QuanLyTauCa.Infrastructure.Http;
using QuanLyTauCa.Infrastructure.Logging;
using QuanLyTauCa.Infrastructure.Storage;
using QuanLyTauCa.Desktop.UI.Features.VesselManagement;
using QuanLyTauCa.Desktop.UI.Features.Authentication;
using QuanLyTauCa.Desktop.UI.ViewModels;

namespace QuanLyTauCa.Desktop.UI;

/// <summary>
/// Dependency Injection configuration
/// Đăng ký tất cả services, handlers, và ViewModels vào ServiceCollection
/// </summary>
public static class DependencyInjection
{
    public static IServiceProvider ConfigureServices()
    {
        var services = new ServiceCollection();

        // === Infrastructure Layer ===
        
        // Logging Service (Singleton)
        services.AddSingleton<ILoggingService, LoggingService>();

        // Secure Storage Service (Singleton)
        services.AddSingleton<ISecureStorageService, SecureStorageService>();

        // HttpClient Configuration
        services.AddHttpClient<IApiClient, ApiClient>(client =>
        {
            // Cấu hình base address từ appsettings (hoặc hardcode cho dev)
            client.BaseAddress = new Uri("http://localhost:4000/");
            client.Timeout = TimeSpan.FromSeconds(30);
        });

        // === Application Layer ===
        
        // MediatR - đăng ký tất cả handlers trong Application assembly
        services.AddMediatR(cfg =>
        {
            cfg.RegisterServicesFromAssemblyContaining<GetVesselListQueryHandler>();
        });

        // === Presentation Layer (ViewModels) ===
        
        // ViewModels (Transient - tạo mới mỗi lần inject)
        services.AddTransient<MainViewModel>();
        services.AddTransient<VesselListViewModel>();
        services.AddTransient<LoginViewModel>();

        // Build ServiceProvider
        return services.BuildServiceProvider();
    }
}
