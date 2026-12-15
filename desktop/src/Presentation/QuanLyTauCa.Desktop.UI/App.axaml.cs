using Avalonia;
using Avalonia.Controls.ApplicationLifetimes;
using Avalonia.Data.Core;
using Avalonia.Data.Core.Plugins;
using Avalonia.Markup.Xaml;
using Avalonia.Threading;
using Avalonia.ReactiveUI;
using System;
using System.Linq;
using Microsoft.Extensions.DependencyInjection;
using QuanLyTauCa.Desktop.UI.Features.Vessels;
using QuanLyTauCa.Desktop.UI.Features.Authentication;
using QuanLyTauCa.Desktop.UI.ViewModels;
using QuanLyTauCa.Desktop.UI.Views;
using ReactiveUI;

namespace QuanLyTauCa.Desktop.UI;

public partial class App : Avalonia.Application
{
    public static IServiceProvider ServiceProvider { get; private set; } = null!;

    public override void Initialize()
    {
        // Align ReactiveUI with Avalonia's dispatcher to keep command notifications on the UI thread.
    RxApp.MainThreadScheduler = AvaloniaScheduler.Instance;

        AvaloniaXamlLoader.Load(this);
        
        // Configure Dependency Injection
        ServiceProvider = DependencyInjection.ConfigureServices();
    }

    public override void OnFrameworkInitializationCompleted()
    {
        if (ApplicationLifetime is IClassicDesktopStyleApplicationLifetime desktop)
        {
            // Avoid duplicate validations from both Avalonia and the CommunityToolkit. 
            // More info: https://docs.avaloniaui.net/docs/guides/development-guides/data-validation#manage-validationplugins
            DisableAvaloniaDataAnnotationValidation();
            
            var shellView = new ShellView();
            var loginViewModel = ServiceProvider.GetRequiredService<LoginViewModel>();
            var loginView = new LoginView
            {
                DataContext = loginViewModel
            };
            shellView.Content = loginView;

            // Handle login completed event
            EventHandler<bool> loginCompletedHandler = null!;
            loginCompletedHandler = async (sender, success) =>
            {
                if (success)
                {
                    // Switch to DashboardView with sidebar navigation after successful login
                    var dashboardViewModel = ServiceProvider.GetRequiredService<DashboardViewModel>();
                    
                    // Set user info (từ login response)
                     // Use User data populated by LoginViewModel if available
                     var user = loginViewModel.CurrentUser;
                     if (user != null)
                     {
                         dashboardViewModel.SetUserInfo(
                             user.Username,
                             user.Email ?? string.Empty, 
                             user.Role ?? string.Empty,
                             user.AvatarUrl,
                             user.FullName,
                             user.Phone);
                     }
                     else
                     {
                         dashboardViewModel.SetUserInfo(loginViewModel.Username ?? "Người dùng", string.Empty, string.Empty);
                     }
                    
                    // CRITICAL: Safety buffer to ensure token propagates to ApiClient
                    // This prevents race condition where views load before token is ready
                    await System.Threading.Tasks.Task.Delay(100);
                    
                    // Handle logout request
                    dashboardViewModel.LogoutRequested += (s, e) =>
                    {
                        // Clear và quay về login view
                        var newLoginViewModel = ServiceProvider.GetRequiredService<LoginViewModel>();
                        var newLoginView = new LoginView
                        {
                            DataContext = newLoginViewModel
                        };
                        
                        // Re-attach the login completed handler
                        newLoginViewModel.LoginCompleted += loginCompletedHandler;
                        
                        shellView.Content = newLoginView;
                    };
                    
                    // Create DashboardView with DashboardViewModel
                    var dashboardView = new DashboardView
                    {
                        DataContext = dashboardViewModel
                    };
                    
                    shellView.Content = dashboardView;
                }
            };
            
            loginViewModel.LoginCompleted += loginCompletedHandler;
            
            desktop.MainWindow = shellView;
        }

        base.OnFrameworkInitializationCompleted();
    }

    private void DisableAvaloniaDataAnnotationValidation()
    {
        // Get an array of plugins to remove
        var dataValidationPluginsToRemove =
            BindingPlugins.DataValidators.OfType<DataAnnotationsValidationPlugin>().ToArray();

        // remove each entry found
        foreach (var plugin in dataValidationPluginsToRemove)
        {
            BindingPlugins.DataValidators.Remove(plugin);
        }
    }
}