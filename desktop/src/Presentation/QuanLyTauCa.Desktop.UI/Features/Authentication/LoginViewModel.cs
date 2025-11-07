using System;
using System.Threading.Tasks;
using System.Windows.Input;
using Avalonia.Threading;
using ReactiveUI;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Desktop.UI.Common.ViewModels;

namespace QuanLyTauCa.Desktop.UI.Features.Authentication;

/// <summary>
/// ViewModel cho Login View
/// </summary>
public class LoginViewModel : ViewModelBase
{
    private readonly IApiClient _apiClient;
    private readonly ISecureStorageService _secureStorage;
    private readonly ILoggingService _logger;

    private string _username = "";
    private string _password = "";
    private bool _isPasswordVisible;

    public string Username
    {
        get => _username;
        set => this.RaiseAndSetIfChanged(ref _username, value);
    }

    public string Password
    {
        get => _password;
        set => this.RaiseAndSetIfChanged(ref _password, value);
    }

    public ICommand LoginCommand { get; }
    public ICommand ForgotPasswordCommand { get; }
    public ICommand RegisterCommand { get; }

    public event EventHandler<bool>? LoginCompleted;

    public bool IsPasswordVisible
    {
        get => _isPasswordVisible;
        set
        {
            if (this.RaiseAndSetIfChanged(ref _isPasswordVisible, value))
            {
                this.RaisePropertyChanged(nameof(PasswordChar));
            }
        }
    }

    public char PasswordChar => _isPasswordVisible ? '\0' : '●';

    public LoginViewModel(
        IApiClient apiClient,
        ISecureStorageService secureStorage,
        ILoggingService logger)
    {
        _apiClient = apiClient;
        _secureStorage = secureStorage;
        _logger = logger;

        // Use simple async command without ReactiveUI complications
        LoginCommand = new AsyncCommand(LoginAsync);
        ForgotPasswordCommand = new AsyncCommand(NavigateToForgotPasswordAsync);
        RegisterCommand = new AsyncCommand(NavigateToRegisterAsync);
    }

    private async Task LoginAsync()
    {
        try
        {
            // Prevent multiple simultaneous login attempts
            if (IsLoading) return;

            // Set loading on UI thread
            await Dispatcher.UIThread.InvokeAsync(() => 
            {
                IsLoading = true;
                ClearError();
            });

            _logger.LogInformation("Attempting login for user: {Username}", Username);

            // Call login API
            var loginRequest = new LoginRequest
            {
                Username = Username,
                Password = Password
            };

            _logger.LogDebug("Login request created for: {Username}", loginRequest.Username);

            var response = await _apiClient.PostAsync<LoginResponse>(
                "api/auth/login",
                loginRequest
            );

            if (!response.Success || response.Data == null)
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Đăng nhập thất bại. Sai tên đăng nhập hoặc mật khẩu.";
                    IsLoading = false;
                });
                return;
            }

            // Save tokens
            _apiClient.SetAccessToken(response.Data.AccessToken);
            await _secureStorage.SaveAsync("refresh_token", response.Data.RefreshToken);
            
            _logger.LogInformation("Login successful for user: {Username}", Username);
            
            // Notify success on UI thread
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                IsLoading = false;
                LoginCompleted?.Invoke(this, true);
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Login error");
            
            // Handle different error types with user-friendly messages
            string errorMsg = "Lỗi không xác định. Vui lòng thử lại.";
            if (ex.Message.Contains("429") || ex.Message.Contains("Too Many Requests"))
            {
                errorMsg = "Quá nhiều yêu cầu đăng nhập. Vui lòng đợi 1 phút và thử lại.";
            }
            else if (ex.Message.Contains("HttpRequestException") || ex.Message.Contains("No connection"))
            {
                errorMsg = "Lỗi kết nối. Vui lòng kiểm tra kết nối mạng và đảm bảo server đang chạy.";
            }
            else if (ex.Message.Contains("400") || ex.Message.Contains("Bad Request"))
            {
                errorMsg = "Thông tin đăng nhập không hợp lệ.";
            }
            else if (ex.Message.Contains("401") || ex.Message.Contains("Unauthorized"))
            {
                errorMsg = "Sai tên đăng nhập hoặc mật khẩu.";
            }
            else if (ex.Message.Contains("500") || ex.Message.Contains("Internal Server"))
            {
                errorMsg = "Lỗi máy chủ. Vui lòng thử lại sau.";
            }
            
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = errorMsg;
                IsLoading = false;
            });
        }
    }

    private async Task NavigateToForgotPasswordAsync()
    {
        // Quick navigation without loading state
        await Task.Run(async () =>
        {
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                try
                {
                    var mainWindow = Avalonia.Application.Current?.ApplicationLifetime 
                        is Avalonia.Controls.ApplicationLifetimes.IClassicDesktopStyleApplicationLifetime desktop 
                        ? desktop.MainWindow as Views.MainWindow 
                        : null;

                    if (mainWindow != null)
                    {
                        var forgotPasswordView = new QuanLyTauCa.Desktop.UI.Features.Auth.ForgotPasswordView
                        {
                            DataContext = new QuanLyTauCa.Desktop.UI.Features.Auth.ForgotPasswordViewModel(_apiClient, _secureStorage, _logger)
                        };
                        mainWindow.Content = forgotPasswordView;
                    }
                }
                catch (Exception ex)
                {
                    _logger.LogError(ex, "Error navigating to forgot password");
                }
            });
        });
    }

    private async Task NavigateToRegisterAsync()
    {
        // Quick navigation without loading state
        await Task.Run(async () =>
        {
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                try
                {
                    var mainWindow = Avalonia.Application.Current?.ApplicationLifetime 
                        is Avalonia.Controls.ApplicationLifetimes.IClassicDesktopStyleApplicationLifetime desktop 
                        ? desktop.MainWindow as Views.MainWindow 
                        : null;

                    if (mainWindow != null)
                    {
                        var registerView = new QuanLyTauCa.Desktop.UI.Features.Auth.RegisterView
                        {
                            DataContext = new QuanLyTauCa.Desktop.UI.Features.Auth.RegisterViewModel(_apiClient, _secureStorage, _logger)
                        };
                        mainWindow.Content = registerView;
                    }
                }
                catch (Exception ex)
                {
                    _logger.LogError(ex, "Error navigating to register");
                }
            });
        });
    }
}

// Response models
public class LoginRequest
{
    public string Username { get; set; } = "";
    public string Password { get; set; } = "";
}

public class LoginResponse
{
    public bool Success { get; set; }
    public LoginData? Data { get; set; }
    public string? Message { get; set; }
}

public class LoginData
{
    public string AccessToken { get; set; } = "";
    public string RefreshToken { get; set; } = "";
    public UserData? User { get; set; }
}

public class UserData
{
    public string UserId { get; set; } = "";
    public string Username { get; set; } = "";
    public string? Email { get; set; }
    public string? FullName { get; set; }
    public string Role { get; set; } = "";
}
