using System;
using System.Net.Http;
using Microsoft.Extensions.DependencyInjection;
using QuanLyTauCa.Application.Common.Interfaces;

using QuanLyTauCa.Application.Common.Interfaces.Services;
using QuanLyTauCa.Application.Services;
using QuanLyTauCa.Infrastructure.Http;
using QuanLyTauCa.Infrastructure.Logging;
using QuanLyTauCa.Infrastructure.Storage;
using QuanLyTauCa.Desktop.UI.Features.Admin.UserManagement;
using QuanLyTauCa.Desktop.UI.Features.Authentication;
using QuanLyTauCa.Desktop.UI.Features.Profile;
using QuanLyTauCa.Desktop.UI.Features.UserProfile;
using QuanLyTauCa.Desktop.UI.Features.Vessels;
using QuanLyTauCa.Desktop.UI.ViewModels;
using QuanLyTauCa.Desktop.UI.Common.Services;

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

        // Secure Storage Service (Singleton) - DPAPI on Windows, no-op elsewhere
        if (OperatingSystem.IsWindows())
        {
            services.AddSingleton<ISecureStorageService, SecureStorageService>();
        }
        else
        {
            services.AddSingleton<ISecureStorageService, NullSecureStorageService>();
        }

        // HttpClient Configuration (singleton ApiClient backed by HttpClientFactory)
        services.AddHttpClient(ApiClient.HttpClientName, client =>
        {
            client.BaseAddress = new Uri("http://localhost:3000/");
            client.Timeout = TimeSpan.FromSeconds(30);
        });

        services.AddSingleton<IApiClient>(sp =>
        {
            var httpClientFactory = sp.GetRequiredService<IHttpClientFactory>();
            var httpClient = httpClientFactory.CreateClient(ApiClient.HttpClientName);
            var logger = sp.GetRequiredService<ILoggingService>();
            var secureStorage = sp.GetRequiredService<ISecureStorageService>();
            return new ApiClient(httpClient, logger, secureStorage);
        });

        // === Application Layer ===
        
        // Register Services
        services.AddScoped<IVesselService, VesselService>();
        services.AddScoped<IAuthService, AuthService>();
        services.AddScoped<IUserManagementService, UserManagementService>();

        // === Presentation Layer (ViewModels) ===
        
        // Navigation Service (Singleton)
        services.AddSingleton<INavigationService, NavigationService>();
        services.AddSingleton<IDialogService, DialogService>();
        services.AddSingleton<IUserRegistrationWorkflow, UserRegistrationWorkflow>();
        
        // ViewModels (Transient - tạo mới mỗi lần inject)
        services.AddTransient<MainViewModel>();
        services.AddTransient<VesselListViewModel>();
        services.AddTransient<LoginViewModel>();
        services.AddTransient<Features.Auth.RegisterViewModel>();
        services.AddTransient<Features.Auth.ForgotPasswordViewModel>();
        services.AddTransient<ChangePasswordViewModel>();
        services.AddTransient<EditProfileViewModel>();
        services.AddTransient<UserProfileViewModel>();
        services.AddTransient<UserRegistrationViewModel>();

        // Build ServiceProvider
        return services.BuildServiceProvider();
    }
}
