using System;
using System.ComponentModel.DataAnnotations;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Input;
using Avalonia.Threading;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Interfaces.Services;
using QuanLyTauCa.Application.DTOs;
using QuanLyTauCa.Desktop.UI.Common.Services;
using QuanLyTauCa.Desktop.UI.Common.ViewModels;
using ReactiveUI;

namespace QuanLyTauCa.Desktop.UI.Features.Authentication;

/// <summary>
/// ViewModel cho Login View
/// </summary>
public class LoginViewModel : ViewModelBase
{
    private readonly IAuthService _authService;
    private readonly ISecureStorageService _secureStorage;
    private readonly ILoggingService _logger;
    private readonly INavigationService _navigationService;

    private string _username = "";
    private string _password = "";
    private bool _rememberMe;
    private bool _isPasswordVisible;
    private DateTime? _accountLockedUntil;
    private CancellationTokenSource? _countdownCancellation;
    private string? _countdownMessage;
    private int _remainingAttempts = 5;

    public string Username
    {
        get => _username;
        set
        {
            this.RaiseAndSetIfChanged(ref _username, value);
            if (!string.IsNullOrEmpty(ErrorMessage))
            {
                ClearError();
            }
        }
    }

    public string Password
    {
        get => _password;
        set
        {
            this.RaiseAndSetIfChanged(ref _password, value);
            if (!string.IsNullOrEmpty(ErrorMessage))
            {
                ClearError();
            }
        }
    }

    public bool RememberMe
    {
        get => _rememberMe;
        set => this.RaiseAndSetIfChanged(ref _rememberMe, value);
    }

    /// <summary>
    /// Countdown message hiển thị real-time (e.g., "Còn 45 giây...")
    /// </summary>
    public string? CountdownMessage
    {
        get => _countdownMessage;
        private set => this.RaiseAndSetIfChanged(ref _countdownMessage, value);
    }

    public ICommand LoginCommand { get; }
    public ICommand ForgotPasswordCommand { get; }
    public ICommand RegisterCommand { get; }

    public event EventHandler<bool>? LoginCompleted;

    /// <summary>
    /// User data returned from successful login (nullable until login)
    /// </summary>
    public UserData? CurrentUser { get; private set; }

    public bool IsPasswordVisible
    {
        get => _isPasswordVisible;
        set
        {
            this.RaiseAndSetIfChanged(ref _isPasswordVisible, value);
            this.RaisePropertyChanged(nameof(PasswordChar));
        }
    }

    public char PasswordChar => _isPasswordVisible ? '\0' : '●';

    /// <summary>
    /// Remaining retry attempts before account is locked. Between 0 and 10.
    /// </summary>
    public int RemainingAttempts
    {
        get => _remainingAttempts;
        private set
        {
            var clampedValue = Math.Max(0, Math.Min(10, value));
            this.RaiseAndSetIfChanged(ref _remainingAttempts, clampedValue);
            this.RaisePropertyChanged(nameof(ShowRemainingAttempts));
            this.RaisePropertyChanged(nameof(RemainingAttemptsMessage));
        }
    }

    public bool ShowRemainingAttempts => RemainingAttempts < 5;

    public string RemainingAttemptsMessage
    {
        get
        {
            if (RemainingAttempts >= 5)
            {
                return "";
            }

            if (RemainingAttempts == 0)
            {
                return "Bạn đã hết lượt thử. Lần đăng nhập tiếp theo sẽ kích hoạt khóa tạm thời.";
            }

            return $"Còn {RemainingAttempts} lần thử trước khi tài khoản bị khóa tạm thời.";
        }
    }

    public LoginViewModel(
        IAuthService authService,
        ISecureStorageService secureStorage,
        ILoggingService logger,
        INavigationService navigationService)
    {
        _authService = authService;
        _secureStorage = secureStorage;
        _logger = logger;
        _navigationService = navigationService;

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

            // Basic validation
            if (string.IsNullOrWhiteSpace(Username))
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Vui lòng nhập tên đăng nhập hoặc email.";
                });
                return;
            }

            // Validate Username format if it's not an email
            bool isEmail = Username.Contains('@') && new EmailAddressAttribute().IsValid(Username);
            if (!isEmail)
            {
                var trimmedUsername = Username.Trim();
                if (trimmedUsername.Length < 4 || trimmedUsername.Length > 32)
                {
                    await Dispatcher.UIThread.InvokeAsync(() =>
                    {
                        ErrorMessage = "Tên đăng nhập phải có ít nhất 4 ký tự và không quá 32 ký tự.";
                    });
                    return;
                }
            }

            if (string.IsNullOrWhiteSpace(Password))
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Vui lòng nhập mật khẩu.";
                });
                return;
            }

            // Validate Password format (Backend rules)
            if (Password.Length < 8 || Password.Length > 128)
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Mật khẩu phải có ít nhất 8 ký tự và không quá 128 ký tự.";
                });
                return;
            }

            // Regex: At least one lowercase, one uppercase, one digit, one special char
            var passwordRegex = new System.Text.RegularExpressions.Regex(@"^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[\W_]).+$");
            if (!passwordRegex.IsMatch(Password))
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Mật khẩu phải bao gồm chữ hoa, chữ thường, một chữ số và một ký tự đặc biệt.";
                });
                return;
            }

            // Set loading on UI thread
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                IsLoading = true;
                ClearError();
            });

            _logger.LogInformation("Attempting login for identifier: {Identifier}", Username);

            // Call login API
            var loginRequest = new LoginRequest
            {
                Password = Password,
                RememberMe = RememberMe
            };

            if (isEmail)
            {
                loginRequest.Email = Username;
                _logger.LogDebug("Login request created with Email: {Email}", loginRequest.Email);
            }
            else
            {
                loginRequest.Username = Username;
                _logger.LogDebug("Login request created with Username: {Username}", loginRequest.Username);
            }

            var response = await _authService.LoginAsync(loginRequest, CancellationToken.None);

            _logger.LogDebug("Login response received: Status={Status}, HasData={HasData}",
                response?.Status ?? "null", response?.Data != null);

            if (response == null || response.Status != "success" || response.Data == null)
            {
                var errorMsg = response?.Message ?? "Đăng nhập thất bại. Sai tên đăng nhập hoặc mật khẩu.";
                _logger.LogWarning("Login failed: {Message}", errorMsg);

                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = errorMsg;
                    IsLoading = false;
                });
                return;
            }

            // Validate response data
            if (string.IsNullOrEmpty(response.Data.AccessToken) ||
                string.IsNullOrEmpty(response.Data.RefreshToken) ||
                response.Data.User == null)
            {
                _logger.LogWarning("Login response missing required data");

                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Lỗi dữ liệu từ server. Vui lòng thử lại.";
                    IsLoading = false;
                });
                return;
            }

            // // Check User Role (Only Admin or Government allowed)
            // var role = response.Data.User.Role?.ToLower();
            // if (role != "admin" && role != "government")
            // {
            //     _logger.LogWarning("Login denied for unauthorized role: {Role}", role);

            //     await Dispatcher.UIThread.InvokeAsync(() =>
            //     {
            //         ErrorMessage = "Bạn không có quyền truy cập. Chỉ Admin hoặc Government mới được phép đăng nhập.";
            //         IsLoading = false;
            //     });
            //     return;
            // }

            // Save tokens
            _authService.SetAccessToken(response.Data.AccessToken);
            await _secureStorage.SaveAsync("refresh_token", response.Data.RefreshToken);

            // Store current user info for other parts of the app
            CurrentUser = response.Data.User;
            RemainingAttempts = 5;

            _logger.LogInformation("Login successful for user: {Username}",
                Username);
            // Notify success on UI thread
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                IsLoading = false;
                LoginCompleted?.Invoke(this, true);
            });
        }
        catch (HttpRequestException httpEx)
        {
            _logger.LogError(httpEx, "HTTP error during login: StatusCode={StatusCode}, Message={Message}",
                httpEx.Data["StatusCode"] ?? "null", httpEx.Message);

            // Extract status code and error code from exception Data
            var statusCode = httpEx.Data["StatusCode"] as int?;
            var errorCode = httpEx.Data["ErrorCode"] as string;

            string errorMsg;

            // Handle specific error codes from backend
            if (statusCode == 429 || errorCode == "LOGIN_ERROR")
            {
                var minutesMatch = System.Text.RegularExpressions.Regex.Match(
                    httpEx.Message, @"sau (\d+) phút");

                if (minutesMatch.Success && int.TryParse(minutesMatch.Groups[1].Value, out int minutes))
                {
                    // Calculate when account will be unlocked
                    _accountLockedUntil = DateTime.Now.AddMinutes(minutes);

                    // Display backend message with lockout details
                    errorMsg = $" {httpEx.Message}\n\n" +
                              $"Kiểm tra lại tên đăng nhập và mật khẩu, hoặc liên hệ quản trị viên nếu cần hỗ trợ.";

                    // Start countdown timer in background
                    _ = StartCountdownTimer();
                    RemainingAttempts = 0;
                }
                else
                {
                    // Fallback if can't parse minutes from backend message
                    errorMsg = $" {httpEx.Message}";
                    RemainingAttempts = 0;
                }
            }
            else if (statusCode == 401)
            {
                // Unauthorized - wrong credentials
                // Backend message: "Tên đăng nhập hoặc mật khẩu không chính xác. Còn X lần thử."

                // Check if message contains "Còn X lần thử"
                var remainingMatch = System.Text.RegularExpressions.Regex.Match(
                    httpEx.Message, @"Còn (\d+) lần thử");

                if (remainingMatch.Success)
                {
                    // Display backend message exactly as returned
                    errorMsg = $"{httpEx.Message}\n\n" +
                              $"Mẹo: Kiểm tra lại tên đăng nhập và mật khẩu.\n" +
                              $"Lưu ý: Sau 5 lần đăng nhập sai, tài khoản sẽ bị khóa 1 phút. Sau 10 lần sẽ bị khóa 5 phút.";

                    if (int.TryParse(remainingMatch.Groups[1].Value, out var remaining))
                    {
                        RemainingAttempts = remaining;
                    }
                }
                else
                {
                    // Generic wrong credentials message
                    errorMsg = "Tên đăng nhập hoặc mật khẩu không chính xác.\n\n" +
                              "Mẹo: Kiểm tra lại thông tin đăng nhập của bạn.\n" +
                              "Lưu ý: Sau 5 lần đăng nhập sai, tài khoản sẽ bị khóa 1 phút. Sau 10 lần sẽ bị khóa 5 phút.";
                    RemainingAttempts = Math.Max(RemainingAttempts - 1, 0);
                }
            }
            else
            {
                // Network or other HTTP errors
                errorMsg = $"Lỗi kết nối: {httpEx.Message}";
            }

            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = errorMsg;
                IsLoading = false;
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Unexpected error during login: {Type} - {Message}",
                ex.GetType().Name, ex.Message);

            // Handle different error types with user-friendly messages
            string errorMsg;

            if (ex.Message.Contains("429") || ex.Message.Contains("Too Many Requests") || ex.Message.Contains("khóa"))
            {
                // Display EXACT backend message - DO NOT override with generic text
                errorMsg = $"{ex.Message}\n\n" +
                          "Vui lòng đợi và thử lại sau.";
            }
            else if (ex.Message.Contains("400") || ex.Message.Contains("Bad Request"))
            {
                // Display backend error message directly
                errorMsg = $" {ex.Message}\n\n" +
                          " Vui lòng kiểm tra lại tên đăng nhập và mật khẩu.";
            }
            else if (ex.Message.Contains("401") || ex.Message.Contains("Unauthorized"))
            {
                // Display backend error message directly
                errorMsg = $" {ex.Message}\n\n" +
                          " Vui lòng kiểm tra lại thông tin đăng nhập.";
            }
            else if (ex.Message.Contains("500") || ex.Message.Contains("Internal Server"))
            {
                errorMsg = " Lỗi máy chủ. Vui lòng thử lại sau.\n\n" +
                          " Nếu lỗi vẫn tiếp tục, liên hệ quản trị viên.";
            }
            else if (ex is UnauthorizedAccessException)
            {
                errorMsg = "Phiên đăng nhập hết hạn. Vui lòng đăng nhập lại.";
            }
            else if (ex.Message.Contains("JsonException") || ex.Message.Contains("deserialization"))
            {
                errorMsg = " Lỗi xử lý dữ liệu từ server.\n\n" +
                          " Vui lòng thử lại hoặc liên hệ quản trị viên.\n" +
                          $"Chi tiết kỹ thuật: {ex.Message}";
            }
            else if (ex.Message.Contains("TaskCanceledException") || ex.Message.Contains("timeout"))
            {
                errorMsg = "Kết nối bị timeout.\n\n" +
                          "Vui lòng kiểm tra:\n" +
                          "Kết nối mạng của bạn\n" +
                          "Backend server đang chạy\n" +
                          "Không có firewall chặn kết nối";
            }
            else
            {
                errorMsg = "Lỗi không xác định xảy ra khi đăng nhập.\n\n" +
                          " Vui lòng thử lại. Nếu lỗi vẫn tiếp tục:\n" +
                          "Kiểm tra kết nối mạng\n" +
                          "Đảm bảo backend server đang chạy\n" +
                          "Liên hệ quản trị viên nếu cần hỗ trợ\n\n" +
                          $"Chi tiết kỹ thuật: {ex.GetType().Name} - {ex.Message}";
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
        _logger.LogInformation("Forgot password requested");

        // Use navigation service
        await Task.Run(() =>
        {
            _navigationService.NavigateToForgotPassword();
        });
    }

    private async Task NavigateToRegisterAsync()
    {
        // Use navigation service
        await Task.Run(() =>
        {
            _navigationService.NavigateToRegister();
        });
    }

    private async Task StartCountdownTimer()
    {
        // Cancel any existing countdown
        _countdownCancellation?.Cancel();
        _countdownCancellation = new CancellationTokenSource();
        var token = _countdownCancellation.Token;

        try
        {
            while (_accountLockedUntil.HasValue && DateTime.Now < _accountLockedUntil.Value)
            {
                if (token.IsCancellationRequested)
                    break;

                var remaining = _accountLockedUntil.Value - DateTime.Now;

                // Update UI on UI thread
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    if (remaining.TotalSeconds > 60)
                    {
                        CountdownMessage = $"⏱️ Còn {(int)remaining.TotalMinutes} phút {remaining.Seconds} giây";
                    }
                    else
                    {
                        CountdownMessage = $"⏱️ Còn {(int)remaining.TotalSeconds} giây";
                    }
                });

                // Wait 1 second before next update
                await Task.Delay(1000, token);
            }

            // Countdown finished - clear error and countdown message
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                CountdownMessage = null;
                _accountLockedUntil = null;

                // Optionally clear error message to allow retry
                if (ErrorMessage?.Contains("khóa tạm thời") == true)
                {
                    ClearError();
                }
            });
        }
        catch (TaskCanceledException)
        {
            // Timer was cancelled, this is expected when user starts typing
            _logger.LogDebug("Countdown timer cancelled");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error in countdown timer");
        }
    }

    protected new void ClearError()
    {
        // Cancel countdown timer when user starts typing or error is cleared
        _countdownCancellation?.Cancel();
        _countdownCancellation = null;

        // Clear countdown message
        CountdownMessage = null;
        _accountLockedUntil = null;

        // Call base implementation to clear ErrorMessage
        base.ClearError();
    }
}
