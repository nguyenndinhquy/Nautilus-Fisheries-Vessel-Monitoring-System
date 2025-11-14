using System;
using System.Threading.Tasks;
using System.Windows.Input;
using Avalonia.Controls;
using Avalonia.Threading;
using Microsoft.Extensions.DependencyInjection;
using ReactiveUI;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Desktop.UI.Common.ViewModels;
using QuanLyTauCa.Desktop.UI.Features.Admin.UserManagement;
using QuanLyTauCa.Desktop.UI.Features.Profile;
using QuanLyTauCa.Desktop.UI.Features.Vessels;
using QuanLyTauCa.Desktop.UI.Views;

namespace QuanLyTauCa.Desktop.UI.ViewModels;

/// <summary>
/// ViewModel chính quản lý navigation và sidebar
/// </summary>
public class MainViewModel : ReactiveObject
{
    private readonly ILoggingService _logger;
    private readonly ISecureStorageService _secureStorage;
    private readonly IApiClient _apiClient;
    private readonly IServiceProvider _serviceProvider;

    private Control? _currentView;
    private string _currentUsername = "Người dùng";
    private string _currentUserEmail = "";
    private string _currentUserRole = "";
    private string _currentUserRoleCode = ""; // Lưu role code (admin, government, fleet_owner, fisherman)
    private string? _currentUserFullName;
    private string? _currentUserPhone;
    private string? _avatarUrl;
    private string? _errorMessage;
    private bool _canManageManagedUsers;

    /// <summary>
    /// View hiện tại đang được hiển thị
    /// </summary>
    public Control? CurrentView
    {
        get => _currentView;
        set => this.RaiseAndSetIfChanged(ref _currentView, value);
    }

    /// <summary>
    /// Tên người dùng hiện tại
    /// </summary>
    public string CurrentUsername
    {
        get => _currentUsername;
        set => this.RaiseAndSetIfChanged(ref _currentUsername, value);
    }

    /// <summary>
    /// Email người dùng hiện tại
    /// </summary>
    public string CurrentUserEmail
    {
        get => _currentUserEmail;
        set => this.RaiseAndSetIfChanged(ref _currentUserEmail, value);
    }

    /// <summary>
    /// Role người dùng hiện tại
    /// </summary>
    public string CurrentUserRole
    {
        get => _currentUserRole;
        set => this.RaiseAndSetIfChanged(ref _currentUserRole, value);
    }

    /// <summary>
    /// Avatar URL của người dùng
    /// </summary>
    public string? AvatarUrl
    {
        get => _avatarUrl;
        set => this.RaiseAndSetIfChanged(ref _avatarUrl, value);
    }

    /// <summary>
    /// Thông báo lỗi
    /// </summary>
    public string? ErrorMessage
    {
        get => _errorMessage;
        set => this.RaiseAndSetIfChanged(ref _errorMessage, value);
    }

    public bool CanManageManagedUsers
    {
        get => _canManageManagedUsers;
        private set => this.RaiseAndSetIfChanged(ref _canManageManagedUsers, value);
    }

    // Navigation Commands
    public ICommand NavigateToVesselManagementCommand { get; }
    public ICommand NavigateToLocationTrackingCommand { get; }
    public ICommand NavigateToFishingLogCommand { get; }
    public ICommand NavigateToReportsCommand { get; }
    public ICommand NavigateToSettingsCommand { get; }
    public ICommand LogoutCommand { get; }
    public ICommand EditProfileCommand { get; }
    public ICommand ChangePasswordCommand { get; }
    public ICommand RegisterCommand { get; }

    // Event để thông báo cần logout
    public event EventHandler? LogoutRequested;

    public MainViewModel(
        ILoggingService logger,
        ISecureStorageService secureStorage,
        IApiClient apiClient,
        IServiceProvider serviceProvider)
    {
        _logger = logger;
        _secureStorage = secureStorage;
        _apiClient = apiClient;
        _serviceProvider = serviceProvider;

        // Initialize commands using AsyncCommand to keep UI access safe
        NavigateToVesselManagementCommand = new AsyncCommand(NavigateToVesselManagementAsync);
        NavigateToLocationTrackingCommand = new AsyncCommand(NavigateToLocationTrackingAsync);
        NavigateToFishingLogCommand = new AsyncCommand(NavigateToFishingLogAsync);
        NavigateToReportsCommand = new AsyncCommand(NavigateToReportsAsync);
        NavigateToSettingsCommand = new AsyncCommand(NavigateToSettingsAsync);
        LogoutCommand = new AsyncCommand(LogoutAsync);
        EditProfileCommand = new AsyncCommand(EditProfileAsync);
        ChangePasswordCommand = new AsyncCommand(ChangePasswordAsync);
        RegisterCommand = new AsyncCommand(RegisterAsync);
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
                    // TODO: Refresh user data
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
