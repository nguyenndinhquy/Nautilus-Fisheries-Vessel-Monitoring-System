using System;
using Avalonia.Controls.ApplicationLifetimes;
using Avalonia.Threading;
using Microsoft.Extensions.DependencyInjection;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Desktop.UI.Features.Authentication;
using QuanLyTauCa.Desktop.UI.Features.Vessels;
using QuanLyTauCa.Desktop.UI.ViewModels;
using QuanLyTauCa.Desktop.UI.Views;

namespace QuanLyTauCa.Desktop.UI.Common.Services;

public class NavigationService : INavigationService
{
    private readonly IServiceProvider _serviceProvider;
    private readonly ILoggingService _logger;
    private EventHandler<bool>? _loginCompletedHandler;

    public NavigationService(IServiceProvider serviceProvider, ILoggingService logger)
    {
        _serviceProvider = serviceProvider;
        _logger = logger;
    }

    public void NavigateToLogin()
    {
        Dispatcher.UIThread.Post(() =>
        {
            try
            {
                var mainWindow = GetMainWindow();
                if (mainWindow == null) return;

                var loginViewModel = _serviceProvider.GetRequiredService<LoginViewModel>();
                var loginView = new LoginView
                {
                    DataContext = loginViewModel
                };

                // Setup login completed handler if not already set
                if (_loginCompletedHandler == null)
                {
                    _loginCompletedHandler = (sender, success) =>
                    {
                        if (success)
                        {
                            NavigateToMain();
                        }
                    };
                }

                // Attach handler
                loginViewModel.LoginCompleted += _loginCompletedHandler;

                mainWindow.Content = loginView;
                _logger.LogInformation("Navigated to Login view");
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error navigating to login");
            }
        });
    }

    public void NavigateToRegister()
    {
        Dispatcher.UIThread.Post(() =>
        {
            try
            {
                var mainWindow = GetMainWindow();
                if (mainWindow == null) return;

                var registerViewModel = _serviceProvider.GetRequiredService<Features.Auth.RegisterViewModel>();
                var registerView = new Features.Auth.RegisterView
                {
                    DataContext = registerViewModel
                };

                mainWindow.Content = registerView;
                _logger.LogInformation("Navigated to Register view");
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error navigating to register");
            }
        });
    }

    public void NavigateToForgotPassword()
    {
        Dispatcher.UIThread.Post(() =>
        {
            try
            {
                var mainWindow = GetMainWindow();
                if (mainWindow == null) return;

                var forgotPasswordViewModel = _serviceProvider.GetRequiredService<Features.Auth.ForgotPasswordViewModel>();
                var forgotPasswordView = new Features.Auth.ForgotPasswordView
                {
                    DataContext = forgotPasswordViewModel
                };

                mainWindow.Content = forgotPasswordView;
                _logger.LogInformation("Navigated to ForgotPassword view");
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error navigating to forgot password");
            }
        });
    }

    public void NavigateToMain()
    {
        Dispatcher.UIThread.Post(() =>
        {
            try
            {
                var mainWindow = GetMainWindow();
                if (mainWindow == null) return;

                var dashboardViewModel = _serviceProvider.GetRequiredService<DashboardViewModel>();
                var vesselListViewModel = _serviceProvider.GetRequiredService<VesselListViewModel>();
                var vesselListView = new VesselListView
                {
                    DataContext = vesselListViewModel
                };

                // Set initial view
                dashboardViewModel.CurrentView = vesselListView;

                // Get current user from login
                var apiClient = _serviceProvider.GetRequiredService<IApiClient>();
                // You may need to fetch user info or pass it through another way
                dashboardViewModel.SetUserInfo("Người dùng", string.Empty, string.Empty);

                // Handle logout
                dashboardViewModel.LogoutRequested += (s, e) =>
                {
                    NavigateToLogin();
                };

                var dashboardView = new DashboardView
                {
                    DataContext = dashboardViewModel
                };

                mainWindow.Content = dashboardView;
                _logger.LogInformation("Navigated to Dashboard view");
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error navigating to main");
            }
        });
    }

    private ShellView? GetMainWindow()
    {
        if (Avalonia.Application.Current?.ApplicationLifetime 
            is IClassicDesktopStyleApplicationLifetime desktop)
        {
            return (desktop.MainWindow as ShellView);
        }
        return null;
    }
}
