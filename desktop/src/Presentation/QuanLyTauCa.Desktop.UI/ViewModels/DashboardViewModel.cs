using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;
using Avalonia.Controls;
using Avalonia.Threading;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using Microsoft.Extensions.DependencyInjection;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Interfaces.Services;
using QuanLyTauCa.Desktop.UI.Common;
using QuanLyTauCa.Desktop.UI.Features.Admin.UserManagement;
using QuanLyTauCa.Desktop.UI.Features.Profile;
using QuanLyTauCa.Desktop.UI.Features.Vessels;
using QuanLyTauCa.Desktop.UI.Features.MonitoringAndMap;
using QuanLyTauCa.Desktop.UI.Features.TripManagement;
using QuanLyTauCa.Desktop.UI.Features.SystemAdmin;
using QuanLyTauCa.Desktop.UI.Features.Settings;
using QuanLyTauCa.Desktop.UI.Features.ReportsAndStatistics;
using QuanLyTauCa.Desktop.UI.Features.Home;
using QuanLyTauCa.Desktop.UI.Views;

namespace QuanLyTauCa.Desktop.UI.ViewModels;

public partial class DashboardViewModel : ObservableObject
{
    private readonly ILoggingService _logger;
    private readonly ISecureStorageService _secureStorage;
    private readonly IApiClient _apiClient;
    private readonly IServiceProvider _serviceProvider;

    [ObservableProperty]
    private Control? _currentView;

    [ObservableProperty]
    private string _currentUsername = "Người dùng";

    [ObservableProperty]
    private string _currentUserEmail = "";

    [ObservableProperty]
    private string _currentUserRole = "";

    [ObservableProperty]
    private string? _avatarUrl;

    [ObservableProperty]
    private string? _errorMessage;

    [ObservableProperty]
    private bool _canManageManagedUsers;

    [ObservableProperty]
    private NavigationItemViewModel? _selectedNavigationItem;

    [ObservableProperty]
    private string _currentUserRoleCode = "";
    
    private string? _currentUserFullName;
    private string? _currentUserPhone;

    public ObservableCollection<NavigationItemViewModel> NavigationItems { get; }
    public ObservableCollection<NavigationItemViewModel> FooterNavigationItems { get; }

    public ICommand LogoutCommand { get; }
    public ICommand EditProfileCommand { get; }
    public ICommand ChangePasswordCommand { get; }
    public ICommand RegisterCommand { get; }

    // Event để thông báo cần logout
    public event EventHandler? LogoutRequested;

    public DashboardViewModel(
        ILoggingService logger,
        ISecureStorageService secureStorage,
        IApiClient apiClient,
        IServiceProvider serviceProvider)
    {
        _logger = logger;
        _secureStorage = secureStorage;
        _apiClient = apiClient;
        _serviceProvider = serviceProvider;

        // User-specific commands
        LogoutCommand = new AsyncRelayCommand(LogoutAsync);
        EditProfileCommand = new AsyncRelayCommand(EditProfileAsync);
        ChangePasswordCommand = new AsyncRelayCommand(ChangePasswordAsync);
        RegisterCommand = new AsyncRelayCommand(RegisterAsync, () => CanManageManagedUsers);

        // Initialize navigation items
        NavigationItems = new ObservableCollection<NavigationItemViewModel>
        {
            new("Trang chủ", IconProvider.Home, new AsyncRelayCommand(NavigateToHomeAsync)),
            new("Giám sát hành trình", IconProvider.Location, new AsyncRelayCommand(NavigateToMonitoringAndMapAsync)),
            new("Quản lý chuyến đi", IconProvider.FishingLog, new AsyncRelayCommand(NavigateToTripManagementAsync)),
            new("Quản lý tàu cá", IconProvider.Vessel, new AsyncRelayCommand(NavigateToVesselManagementAsync)),
            new("Báo cáo và thống kê", IconProvider.Reports, new AsyncRelayCommand(NavigateToReportsAndStatisticsAsync))
        };

        FooterNavigationItems = new ObservableCollection<NavigationItemViewModel>
        {
            new("Cài Đặt", IconProvider.Settings, new AsyncRelayCommand(NavigateToSettingsAsync))
        };
        
        // Set the initial view
        SelectedNavigationItem = NavigationItems.FirstOrDefault();
    }

    partial void OnSelectedNavigationItemChanged(NavigationItemViewModel? value)
    {
        if (value?.Command.CanExecute(null) ?? false)
        {
            value.Command.Execute(null);
        }
    }

    /// <summary>
    /// Set thông tin người dùng sau khi đăng nhập
    /// </summary>
    public void SetUserInfo(string username, string email, string role, string? avatarUrl = null, string? fullName = null, string? phone = null)
    {
        CurrentUsername = username;
        CurrentUserEmail = email;
        AvatarUrl = avatarUrl;
        _currentUserFullName = fullName ?? username;
        _currentUserPhone = phone ?? "";
        CurrentUserRoleCode = role;
        CanManageManagedUsers = role is "admin" or "government";

        CurrentUserRole = role switch
        {
            "admin" => "Quản trị viên",
            "government" => "Cơ quan chính phủ",
            "fleet_owner" => "Chủ đội tàu",
            "fisherman" => "Ngư dân",
            _ => "Người dùng"
        };

        _logger.LogInformation("User info set: {Username} ({Role})", username, role);
    }

    private async Task NavigateToHomeAsync()
    {
        Console.WriteLine("🔵 NavigateToHomeAsync STARTED");
        _logger.LogInformation("Navigating to Home");
        await Dispatcher.UIThread.InvokeAsync(() =>
        {
            try
            {
                Console.WriteLine("🔵 Creating HomeViewModel...");
                ErrorMessage = null;
                var viewModel = _serviceProvider.GetRequiredService<HomeViewModel>();
                
                Console.WriteLine("🔵 Creating HomeView...");
                CurrentView = new HomeView { DataContext = viewModel };
                
                Console.WriteLine("✅ HomeView loaded successfully");
            }
            catch (Exception ex)
            {
                Console.WriteLine($"❌ NAVIGATION FAILED: {ex.Message}");
                Console.WriteLine($"   Stack: {ex.StackTrace}");
                _logger.LogError(ex, "Failed to navigate to Home view");
                ErrorMessage = $"Không thể mở trang Trang chủ: {ex.Message}";
            }
        });
    }

    private async Task NavigateToMonitoringAndMapAsync()
    {
        _logger.LogInformation("Navigating to Monitoring and Map");
        await Dispatcher.UIThread.InvokeAsync(() =>
        {
            try
            {
                ErrorMessage = null;
                var viewModel = _serviceProvider.GetRequiredService<MonitoringAndMapViewModel>();
                CurrentView = new MonitoringAndMapView(viewModel);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to navigate to Monitoring and Map view");
                ErrorMessage = $"Không thể mở trang Giám sát và Bản đồ: {ex.Message}";
            }
        });
    }

    private async Task NavigateToTripManagementAsync()
    {
        _logger.LogInformation("Navigating to Trip Management");
        await Dispatcher.UIThread.InvokeAsync(async () =>
        {
            try
            {
                ErrorMessage = null;
                // Use ActivatorUtilities to inject services + manual navigation callback
                var viewModel = ActivatorUtilities.CreateInstance<TripManagementViewModel>(_serviceProvider, 
                    (Action<string>)NavigateToTripDetail,
                    (Action)NavigateToCreateTrip);
                
                await viewModel.InitializeAsync();

                var view = new TripManagementView
                {
                    DataContext = viewModel
                };
                CurrentView = view;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to navigate to Trip Management view");
                ErrorMessage = $"Không thể mở trang Quản lý chuyến đi: {ex.Message}";
            }
        });
    }

    private void NavigateToTripDetail(string tripId)
    {
        _logger.LogInformation($"Navigating to Trip Detail: {tripId}");
        Dispatcher.UIThread.Post(async () =>
        {
            try
            {
                ErrorMessage = null;
                // Use ActivatorUtilities to inject services + manual navigation callback
                var viewModel = ActivatorUtilities.CreateInstance<TripDetailViewModel>(_serviceProvider, 
                    (Action)(() => _ = NavigateToTripManagementAsync()));
                
                await viewModel.LoadTripAsync(tripId);

                var view = new TripDetailView
                {
                    DataContext = viewModel
                };

                CurrentView = view;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to navigate to trip detail view");
                ErrorMessage = $"Không thể mở chi tiết chuyến đi: {ex.Message}";
            }
        });
    }

    private void NavigateToCreateTrip()
    {
        _logger.LogInformation("Navigating to Create Trip");
        Dispatcher.UIThread.Post(async () =>
        {
            try
            {
                ErrorMessage = null;
                // Get IVesselService from DI
                var vesselService = _serviceProvider.GetRequiredService<IVesselService>();
                
                // Use ActivatorUtilities to inject services + manual navigation callback
                var viewModel = ActivatorUtilities.CreateInstance<CreateTripViewModel>(_serviceProvider, 
                    vesselService,
                    (Action)(() => _ = NavigateToTripManagementAsync()));
                
                await viewModel.InitializeAsync();

                var view = new CreateTripView
                {
                    DataContext = viewModel
                };

                CurrentView = view;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to navigate to create trip view");
                ErrorMessage = $"Không thể mở trang tạo chuyến đi: {ex.Message}";
            }
        });
    }

    private async Task NavigateToVesselManagementAsync()
    {
        _logger.LogInformation("Navigating to Vessel Management");
        await Dispatcher.UIThread.InvokeAsync(() =>
        {
            try
            {
                ErrorMessage = null;
                var viewModel = _serviceProvider.GetRequiredService<VesselListViewModel>();
                viewModel.SetCurrentUserRole(CurrentUserRoleCode);
                
                var view = new VesselListView { DataContext = viewModel };
                
                // Set view immediately
                CurrentView = view;
                
                // Load data in background
                _ = viewModel.InitializeAsync();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to navigate to vessel list view");
                ErrorMessage = $"Không thể mở trang tàu cá: {ex.Message}";
            }
        });
    }

    private void NavigateToVesselDetail(string vesselId)

    {
        _logger.LogInformation($"Navigating to Vessel Detail: {vesselId}");
        Dispatcher.UIThread.Post(async () =>
        {
            try
            {
                ErrorMessage = null;
                // Use ActivatorUtilities to inject services + manual navigation callback
                var viewModel = ActivatorUtilities.CreateInstance<VesselDetailViewModel>(_serviceProvider, 
                    (Action)(() => _ = NavigateToVesselManagementAsync()));
                
                await viewModel.LoadVesselAsync(vesselId);

                var view = new VesselDetailView
                {
                    DataContext = viewModel
                };

                CurrentView = view;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to navigate to vessel detail view");
                ErrorMessage = $"Không thể mở chi tiết tàu: {ex.Message}";
            }
        });
    }

    private async Task NavigateToReportsAndStatisticsAsync()
    {
        _logger.LogInformation("Navigating to Reports and Statistics");
        await Dispatcher.UIThread.InvokeAsync(() =>
        {
            try
            {
                ErrorMessage = null;
                var viewModel = _serviceProvider.GetRequiredService<ReportsAndStatisticsViewModel>();
                CurrentView = new ReportsAndStatisticsView { DataContext = viewModel };
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to navigate to Reports and Statistics view");
                ErrorMessage = $"Không thể mở trang Báo cáo và Thống kê: {ex.Message}";
            }
        });
    }

    private async Task NavigateToSystemAdminAsync()
    {
        _logger.LogInformation("Navigating to System Administration");
        await Dispatcher.UIThread.InvokeAsync(() =>
        {
            try
            {
                ErrorMessage = null;
                var viewModel = _serviceProvider.GetRequiredService<SystemAdminViewModel>();
                CurrentView = new SystemAdminView { DataContext = viewModel };
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to navigate to System Administration view");
                ErrorMessage = $"Không thể mở trang Quản trị hệ thống: {ex.Message}";
            }
        });
    }

    private async Task NavigateToSettingsAsync()
    {
        _logger.LogInformation("Navigating to Settings");
        await Dispatcher.UIThread.InvokeAsync(() =>
        {
            try
            {
                ErrorMessage = null;
                var viewModel = _serviceProvider.GetRequiredService<SettingsViewModel>();
                CurrentView = new SettingsView { DataContext = viewModel };
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to navigate to Settings view");
                ErrorMessage = $"Không thể mở trang Cài đặt: {ex.Message}";
            }
        });
    }

    private async Task LogoutAsync()
    {
        _logger.LogInformation("User logging out");

        try
        {
            await _secureStorage.RemoveAsync("refresh_token");
            _apiClient.SetAccessToken(null);

            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                CurrentUsername = "Người dùng";
                CurrentUserEmail = string.Empty;
                CurrentUserRole = string.Empty;

                LogoutRequested?.Invoke(this, EventArgs.Empty);
            });

            _logger.LogInformation("Logout successful, clearing session");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error during logout");
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = $"Lỗi khi đăng xuất: {ex.Message}";
            });
        }
    }

    private async Task EditProfileAsync()
    {
        _logger.LogInformation("Opening Edit Profile dialog");

        await Dispatcher.UIThread.InvokeAsync(async () =>
        {
            try
            {
                var viewModel = _serviceProvider.GetRequiredService<Features.Profile.EditProfileViewModel>();
                
                // Load current user profile
                viewModel.LoadUserProfile(
                    CurrentUsername,
                    CurrentUserEmail,
                    _currentUserFullName ?? CurrentUsername,
                    _currentUserPhone ?? "",
                    CurrentUserRoleCode,
                    AvatarUrl
                );

                var dialog = new EditProfileView(viewModel);
                
                // Subscribe to profile updated event
                viewModel.ProfileUpdated += (s, e) =>
                {
                    _logger.LogInformation("Profile updated, refreshing data");
                };

                var topLevel = Avalonia.Application.Current?.ApplicationLifetime is Avalonia.Controls.ApplicationLifetimes.IClassicDesktopStyleApplicationLifetime desktop
                    ? desktop.MainWindow
                    : null;
                
                if (topLevel != null)
                {
                    await dialog.ShowDialog(topLevel);
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error opening edit profile dialog");
                ErrorMessage = $"Lỗi mở dialog: {ex.Message}";
            }
        });
    }

    private async Task ChangePasswordAsync()
    {
        _logger.LogInformation("Opening Change Password dialog");

        await Dispatcher.UIThread.InvokeAsync(async () =>
        {
            try
            {
                var viewModel = _serviceProvider.GetRequiredService<Features.Profile.ChangePasswordViewModel>();
                var dialog = new ChangePasswordView(viewModel);
                
                // Subscribe to password changed event
                viewModel.PasswordChanged += async (s, e) =>
                {
                    _logger.LogInformation("Password changed, logging out");
                    await LogoutAsync();
                };

                var topLevel = Avalonia.Application.Current?.ApplicationLifetime is Avalonia.Controls.ApplicationLifetimes.IClassicDesktopStyleApplicationLifetime desktop
                    ? desktop.MainWindow
                    : null;
                
                if (topLevel != null)
                {
                    await dialog.ShowDialog(topLevel);
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error opening change password dialog");
                ErrorMessage = $"Lỗi mở dialog: {ex.Message}";
            }
        });
    }

    private async Task RegisterAsync()
    {
        _logger.LogInformation("Opening Register page");

        if (!CanManageManagedUsers)
        {
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = "Bạn không có quyền truy cập chức năng này.";
            });
            return;
        }

        await Dispatcher.UIThread.InvokeAsync(async () =>
        {
            try
            {
                ErrorMessage = null;
                var viewModel = _serviceProvider.GetRequiredService<UserRegistrationViewModel>();
                var view = new UserRegistrationView
                {
                    DataContext = viewModel
                };

                CurrentView = view;
                await viewModel.InitializeAsync();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to open user registration view");
                ErrorMessage = $"Không thể mở trang quản lý tài khoản: {ex.Message}";
            }
        });
    }
}
