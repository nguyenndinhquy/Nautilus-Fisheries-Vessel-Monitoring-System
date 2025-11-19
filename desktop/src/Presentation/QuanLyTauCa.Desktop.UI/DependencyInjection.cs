using System;
using System.Net.Http;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using Serilog;
using Serilog.Events;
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

public static class DependencyInjection
{
    public static IServiceProvider ConfigureServices()
    {
        var services = new ServiceCollection();

        // Build configuration to read appsettings.json
        var configuration = new ConfigurationBuilder()
            .SetBasePath(AppDomain.CurrentDomain.BaseDirectory)
            .AddJsonFile("appsettings.json", optional: false, reloadOnChange: true)
            .Build();
        
        services.AddSingleton<IConfiguration>(configuration);

        // Configure Serilog
        Log.Logger = new LoggerConfiguration()
            .MinimumLevel.Debug() 
            .MinimumLevel.Override("Microsoft", LogEventLevel.Information) 
            .Enrich.FromLogContext()
            .WriteTo.Console() 
            .CreateLogger();

        // Add Serilog to the logging pipeline
        services.AddLogging(loggingBuilder =>
        {
            loggingBuilder.ClearProviders(); 
            loggingBuilder.AddSerilog(dispose: true);
        });

        // === Infrastructure Layer ===
        // Logging Service (Singleton) - Use the ILogger from DI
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
            // Read ApiBaseUrl from configuration
            var apiBaseUrl = configuration["ApiBaseUrl"] ?? throw new InvalidOperationException("ApiBaseUrl not found in configuration.");
            client.BaseAddress = new Uri(apiBaseUrl);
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
        services.AddTransient<DashboardViewModel>();
        services.AddTransient<VesselListViewModel>();
        services.AddTransient<LoginViewModel>();
        services.AddTransient<Features.Auth.RegisterViewModel>();
        services.AddTransient<Features.Auth.ForgotPasswordViewModel>();
        services.AddTransient<ChangePasswordViewModel>();
        services.AddTransient<EditProfileViewModel>();
        services.AddTransient<UserProfileViewModel>();
        services.AddTransient<UserRegistrationViewModel>();

        // Register new feature ViewModels
        services.AddTransient<Features.MonitoringAndMap.MonitoringAndMapViewModel>();
        services.AddTransient<Features.TripManagement.TripManagementViewModel>();
        services.AddTransient<Features.SystemAdmin.SystemAdminViewModel>();
        services.AddTransient<Features.Settings.SettingsViewModel>();
        services.AddTransient<Features.ReportsAndStatistics.ReportsAndStatisticsViewModel>();
        services.AddTransient<Features.Home.HomeViewModel>();

        // Build ServiceProvider
        return services.BuildServiceProvider();
    }
}
