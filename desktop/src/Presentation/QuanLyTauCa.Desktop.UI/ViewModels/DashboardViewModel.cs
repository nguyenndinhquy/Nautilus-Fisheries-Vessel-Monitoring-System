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
using QuanLyTauCa.Desktop.UI.Common;
using QuanLyTauCa.Desktop.UI.Features.Admin.UserManagement;
using QuanLyTauCa.Desktop.UI.Features.Profile;
using QuanLyTauCa.Desktop.UI.Features.Vessels;
using QuanLyTauCa.Desktop.UI.Views;

namespace QuanLyTauCa.Desktop.UI.ViewModels;

[INotifyPropertyChanged]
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
            new("Quản Lý Tàu Cá", IconProvider.Vessel, new AsyncRelayCommand(NavigateToVesselManagementAsync)),
            new("Giám Sát Vị Trí", IconProvider.Location, new AsyncRelayCommand(NavigateToLocationTrackingAsync)),
            new("Nhật Ký Đánh Bắt", IconProvider.FishingLog, new AsyncRelayCommand(NavigateToFishingLogAsync)),
            new("Báo Cáo & Thống Kê", IconProvider.Reports, new AsyncRelayCommand(NavigateToReportsAsync))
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
        _currentUserRoleCode = role;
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

    private async Task NavigateToVesselManagementAsync()
    {
        _logger.LogInformation("Navigating to Vessel Management");
        await Dispatcher.UIThread.InvokeAsync(() =>
        {
            try
            {
                ErrorMessage = null;
                var viewModel = _serviceProvider.GetRequiredService<VesselListViewModel>();
                viewModel.SetCurrentUserRole(_currentUserRoleCode);
                var view = new VesselListView
                {
                    DataContext = viewModel
                };

                CurrentView = view;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to navigate to vessel list view");
                ErrorMessage = $"Không thể mở trang tàu cá: {ex.Message}";
            }
        });
    }

    private async Task NavigateToLocationTrackingAsync()
    {
        _logger.LogInformation("Navigating to Location Tracking");
        await Dispatcher.UIThread.InvokeAsync(() =>
        {
            ErrorMessage = "Chức năng Giám Sát Vị Trí đang được phát triển...";
        });
    }

    private async Task NavigateToFishingLogAsync()
    {
        _logger.LogInformation("Navigating to Fishing Log");
        await Dispatcher.UIThread.InvokeAsync(() =>
        {
            ErrorMessage = "Chức năng Nhật Ký Đánh Bắt đang được phát triển...";
        });
    }

    private async Task NavigateToReportsAsync()
    {
        _logger.LogInformation("Navigating to Reports");
        await Dispatcher.UIThread.InvokeAsync(() =>
        {
            ErrorMessage = "Chức năng Báo Cáo & Thống Kê đang được phát triển...";
        });
    }

    private async Task NavigateToSettingsAsync()
    {
        _logger.LogInformation("Navigating to Settings");
        await Dispatcher.UIThread.InvokeAsync(() =>
        {
            ErrorMessage = "Chức năng Cài Đặt đang được phát triển...";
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
                    _currentUserRoleCode,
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
