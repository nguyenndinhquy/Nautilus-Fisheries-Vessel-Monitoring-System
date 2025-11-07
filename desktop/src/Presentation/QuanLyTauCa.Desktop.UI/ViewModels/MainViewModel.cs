using System;
using System.Threading.Tasks;
using System.Windows.Input;
using Avalonia.Controls;
using Avalonia.Threading;
using ReactiveUI;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Desktop.UI.Common.ViewModels;

namespace QuanLyTauCa.Desktop.UI.ViewModels;

/// <summary>
/// ViewModel chính quản lý navigation và sidebar
/// </summary>
public class MainViewModel : ReactiveObject
{
    private readonly ILoggingService _logger;
    private readonly ISecureStorageService _secureStorage;
    private readonly IApiClient _apiClient;
    private Control? _currentView;
    private string _currentUsername = "Người dùng";
    private string _currentUserEmail = "";
    private string _currentUserRole = "";
    private string? _errorMessage;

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
    /// Thông báo lỗi
    /// </summary>
    public string? ErrorMessage
    {
        get => _errorMessage;
        set => this.RaiseAndSetIfChanged(ref _errorMessage, value);
    }

    // Navigation Commands
    public ICommand NavigateToVesselManagementCommand { get; }
    public ICommand NavigateToLocationTrackingCommand { get; }
    public ICommand NavigateToFishingLogCommand { get; }
    public ICommand NavigateToReportsCommand { get; }
    public ICommand NavigateToSettingsCommand { get; }
    public ICommand LogoutCommand { get; }

    // Event để thông báo cần logout
    public event EventHandler? LogoutRequested;

    public MainViewModel(
        ILoggingService logger,
        ISecureStorageService secureStorage,
        IApiClient apiClient)
    {
        _logger = logger;
        _secureStorage = secureStorage;
        _apiClient = apiClient;

        // Initialize commands using AsyncCommand to keep UI access safe
        NavigateToVesselManagementCommand = new AsyncCommand(NavigateToVesselManagementAsync);
        NavigateToLocationTrackingCommand = new AsyncCommand(NavigateToLocationTrackingAsync);
        NavigateToFishingLogCommand = new AsyncCommand(NavigateToFishingLogAsync);
        NavigateToReportsCommand = new AsyncCommand(NavigateToReportsAsync);
        NavigateToSettingsCommand = new AsyncCommand(NavigateToSettingsAsync);
        LogoutCommand = new AsyncCommand(LogoutAsync);
    }

    /// <summary>
    /// Set thông tin người dùng sau khi đăng nhập
    /// </summary>
    public void SetUserInfo(string username, string email, string role)
    {
        CurrentUsername = username;
        CurrentUserEmail = email;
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
            // CurrentView sẽ được set từ App.axaml.cs hoặc MainWindow
            ErrorMessage = null;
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
}
