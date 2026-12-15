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
        Dispatcher.UIThread.Post(async () =>
        {
            try
            {
                var mainWindow = GetMainWindow();
                if (mainWindow == null) return;

                var dashboardViewModel = _serviceProvider.GetRequiredService<DashboardViewModel>();
                
                // Get user info from the LoginViewModel that just completed login
                // We need to find it through the current window's content
                var loginView = mainWindow.Content as LoginView;
                var loginViewModel = loginView?.DataContext as LoginViewModel;
                
                if (loginViewModel?.CurrentUser != null)
                {
                    var user = loginViewModel.CurrentUser;
                    _logger.LogInformation("Setting user info from login: {Username}, Role: {Role}", 
                        user.Username, user.Role);
                    
                    dashboardViewModel.SetUserInfo(
                        user.Username ?? "User",
                        user.Email ?? "",
                        user.Role ?? "",
                        user.AvatarUrl,
                        user.FullName,
                        user.Phone
                    );
                }
                else
                {
                    _logger.LogWarning("Could not retrieve user info from LoginViewModel, using defaults");
                    dashboardViewModel.SetUserInfo("Người dùng", string.Empty, string.Empty);
                }
                
                // Create vessel list view and initialize it
                var vesselListViewModel = _serviceProvider.GetRequiredService<VesselListViewModel>();
                
                // Set the user role for permissions
                vesselListViewModel.SetCurrentUserRole(dashboardViewModel.CurrentUserRoleCode);
                
                // Initialize to load vessels from API
                await vesselListViewModel.InitializeAsync();
                
                var vesselListView = new VesselListView
                {
                    DataContext = vesselListViewModel
                };

                // Set initial view
                dashboardViewModel.CurrentView = vesselListView;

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
                _logger.LogInformation("Navigated to Dashboard view with user role: {Role}", 
                    dashboardViewModel.CurrentUserRoleCode);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error navigating to main");
            }
        });
    }

    public void NavigateToVesselDetail(string? vesselId)
    {
        Dispatcher.UIThread.Post(async () =>
        {
            try
            {
                _logger.LogInformation("Navigating to Vessel Detail: {VesselId}", vesselId ?? "NEW");
                
                // Get DashboardViewModel from main window
                var mainWindow = GetMainWindow();
                if (mainWindow?.Content is DashboardView dashboardView && 
                    dashboardView.DataContext is DashboardViewModel dashboardViewModel)
                {
                    // Create vessel detail view model with go back callback
                    var viewModel = Microsoft.Extensions.DependencyInjection.ActivatorUtilities.CreateInstance<VesselDetailViewModel>(
                        _serviceProvider,
                        (Action)(() =>
                        {
                            // Navigate back to vessel list
                            _logger.LogInformation("Navigating back to vessel list");
                            var vesselListViewModel = _serviceProvider.GetRequiredService<VesselListViewModel>();
                            vesselListViewModel.SetCurrentUserRole(dashboardViewModel.CurrentUserRoleCode);
                            var vesselListView = new VesselListView { DataContext = vesselListViewModel };
                            dashboardViewModel.CurrentView = vesselListView;
                            _ = vesselListViewModel.InitializeAsync();
                        })
                    );

                    // Set user role for permissions
                    viewModel.SetCurrentUserRole(dashboardViewModel.CurrentUserRoleCode);

                    // Initialize with vessel ID (null for new vessel)
                    await viewModel.InitializeAsync(vesselId);

                    var view = new VesselDetailView
                    {
                        DataContext = viewModel
                    };

                    dashboardViewModel.CurrentView = view;
                }
                else
                {
                    _logger.LogWarning("Could not navigate to vessel detail - DashboardViewModel not found");
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error navigating to vessel detail");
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
