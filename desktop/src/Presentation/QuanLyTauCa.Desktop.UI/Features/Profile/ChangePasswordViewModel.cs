using System;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows.Input;
using Avalonia.Threading;
using ReactiveUI;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Desktop.UI.Common.ViewModels;

namespace QuanLyTauCa.Desktop.UI.Features.Profile;

public class ChangePasswordViewModel : ReactiveObject
{
    private readonly ILoggingService _logger;
    private readonly IApiClient _apiClient;
    private readonly ISecureStorageService _secureStorage;
    
    private string _currentPassword = string.Empty;
    private string _newPassword = string.Empty;
    private string _confirmPassword = string.Empty;
    private char _currentPasswordChar = '●';
    private char _newPasswordChar = '●';
    private char _confirmPasswordChar = '●';
    private bool _isCurrentPasswordVisible;
    private bool _isNewPasswordVisible;
    private bool _isConfirmPasswordVisible;
    private bool _isLoading;
    private string? _errorMessage;
    private string? _successMessage;
    private string _passwordStrength = string.Empty;
    private string _passwordStrengthColor = "#E0E0E0";

    public string CurrentPassword
    {
        get => _currentPassword;
        set => this.RaiseAndSetIfChanged(ref _currentPassword, value);
    }

    public string NewPassword
    {
        get => _newPassword;
        set
        {
            this.RaiseAndSetIfChanged(ref _newPassword, value);
            UpdatePasswordStrength();
        }
    }

    public string ConfirmPassword
    {
        get => _confirmPassword;
        set => this.RaiseAndSetIfChanged(ref _confirmPassword, value);
    }

    public char CurrentPasswordChar
    {
        get => _currentPasswordChar;
        set => this.RaiseAndSetIfChanged(ref _currentPasswordChar, value);
    }

    public char NewPasswordChar
    {
        get => _newPasswordChar;
        set => this.RaiseAndSetIfChanged(ref _newPasswordChar, value);
    }

    public char ConfirmPasswordChar
    {
        get => _confirmPasswordChar;
        set => this.RaiseAndSetIfChanged(ref _confirmPasswordChar, value);
    }

    public bool IsCurrentPasswordVisible
    {
        get => _isCurrentPasswordVisible;
        set
        {
            this.RaiseAndSetIfChanged(ref _isCurrentPasswordVisible, value);
            CurrentPasswordChar = value ? '\0' : '●';
        }
    }

    public bool IsNewPasswordVisible
    {
        get => _isNewPasswordVisible;
        set
        {
            this.RaiseAndSetIfChanged(ref _isNewPasswordVisible, value);
            NewPasswordChar = value ? '\0' : '●';
        }
    }

    public bool IsConfirmPasswordVisible
    {
        get => _isConfirmPasswordVisible;
        set
        {
            this.RaiseAndSetIfChanged(ref _isConfirmPasswordVisible, value);
            ConfirmPasswordChar = value ? '\0' : '●';
        }
    }

    public bool IsLoading
    {
        get => _isLoading;
        set => this.RaiseAndSetIfChanged(ref _isLoading, value);
    }

    public string? ErrorMessage
    {
        get => _errorMessage;
        set => this.RaiseAndSetIfChanged(ref _errorMessage, value);
    }

    public string? SuccessMessage
    {
        get => _successMessage;
        set => this.RaiseAndSetIfChanged(ref _successMessage, value);
    }

    public string PasswordStrength
    {
        get => _passwordStrength;
        set => this.RaiseAndSetIfChanged(ref _passwordStrength, value);
    }

    public string PasswordStrengthColor
    {
        get => _passwordStrengthColor;
        set => this.RaiseAndSetIfChanged(ref _passwordStrengthColor, value);
    }

    public ICommand SaveCommand { get; }
    public ICommand CancelCommand { get; }

    public event EventHandler? CloseRequested;
    public event EventHandler? PasswordChanged;

    public ChangePasswordViewModel(
        ILoggingService logger,
        IApiClient apiClient,
        ISecureStorageService secureStorage)
    {
        _logger = logger;
        _apiClient = apiClient;
        _secureStorage = secureStorage;

        SaveCommand = new AsyncCommand(SaveAsync);
        CancelCommand = new AsyncCommand(CancelAsync);
    }

    private void UpdatePasswordStrength()
    {
        if (string.IsNullOrEmpty(NewPassword))
        {
            PasswordStrength = string.Empty;
            PasswordStrengthColor = "#E0E0E0";
            return;
        }

        int score = 0;

        // Length check
        if (NewPassword.Length >= 8) score++;
        if (NewPassword.Length >= 12) score++;

        // Uppercase
        if (NewPassword.Any(char.IsUpper)) score++;

        // Lowercase
        if (NewPassword.Any(char.IsLower)) score++;

        // Digit
        if (NewPassword.Any(char.IsDigit)) score++;

        // Special character
        if (Regex.IsMatch(NewPassword, @"[!@#$%^&*()_+\-=\[\]{};':""\\|,.<>\/?]")) score++;

        if (score <= 2)
        {
            PasswordStrength = "Yếu";
            PasswordStrengthColor = "#F44336";
        }
        else if (score <= 4)
        {
            PasswordStrength = "Trung bình";
            PasswordStrengthColor = "#FF9800";
        }
        else
        {
            PasswordStrength = "Mạnh";
            PasswordStrengthColor = "#4CAF50";
        }
    }

    private async Task SaveAsync()
    {
        ErrorMessage = null;
        SuccessMessage = null;

        // Validation
        if (string.IsNullOrWhiteSpace(CurrentPassword))
        {
            ErrorMessage = "Vui lòng nhập mật khẩu hiện tại";
            return;
        }

        if (string.IsNullOrWhiteSpace(NewPassword))
        {
            ErrorMessage = "Vui lòng nhập mật khẩu mới";
            return;
        }

        if (NewPassword.Length < 8)
        {
            ErrorMessage = "Mật khẩu mới phải có ít nhất 8 ký tự";
            return;
        }

        if (!NewPassword.Any(char.IsUpper))
        {
            ErrorMessage = "Mật khẩu mới phải có ít nhất 1 chữ hoa";
            return;
        }

        if (!NewPassword.Any(char.IsLower))
        {
            ErrorMessage = "Mật khẩu mới phải có ít nhất 1 chữ thường";
            return;
        }

        if (!NewPassword.Any(char.IsDigit))
        {
            ErrorMessage = "Mật khẩu mới phải có ít nhất 1 chữ số";
            return;
        }

        if (!Regex.IsMatch(NewPassword, @"[!@#$%^&*()_+\-=\[\]{};':""\\|,.<>\/?]"))
        {
            ErrorMessage = "Mật khẩu mới phải có ít nhất 1 ký tự đặc biệt";
            return;
        }

        if (NewPassword != ConfirmPassword)
        {
            ErrorMessage = "Mật khẩu xác nhận không khớp";
            return;
        }

        if (CurrentPassword == NewPassword)
        {
            ErrorMessage = "Mật khẩu mới phải khác mật khẩu hiện tại";
            return;
        }

        try
        {
            IsLoading = true;
            _logger.LogInformation("Submitting change password request");

            var response = await _apiClient.ChangePasswordAsync(CurrentPassword, NewPassword);

            if (!response.Success)
            {
                ErrorMessage = string.IsNullOrWhiteSpace(response.Message)
                    ? "Không thể đổi mật khẩu lúc này. Vui lòng thử lại sau."
                    : response.Message;
                return;
            }

            SuccessMessage = string.IsNullOrWhiteSpace(response.Message)
                ? "Đổi mật khẩu thành công!"
                : response.Message;

            _logger.LogInformation("Password changed successfully, clearing cached credentials");

            await _secureStorage.ClearAllAsync();
            _apiClient.SetAccessToken(null);

            await Task.Delay(1200);

            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                PasswordChanged?.Invoke(this, EventArgs.Empty);
                CloseRequested?.Invoke(this, EventArgs.Empty);
            });
        }
        catch (HttpRequestException httpEx)
        {
            _logger.LogError(httpEx, "HTTP error changing password");

            var statusCode = HttpStatusCode.InternalServerError;
            if (httpEx.Data.Contains("StatusCode") && httpEx.Data["StatusCode"] is int statusCodeValue)
            {
                statusCode = (HttpStatusCode)statusCodeValue;
            }

            ErrorMessage = statusCode switch
            {
                HttpStatusCode.BadRequest => "Mật khẩu hiện tại không chính xác hoặc mật khẩu mới không hợp lệ.",
                HttpStatusCode.Unauthorized => "Phiên làm việc đã hết hạn, vui lòng đăng nhập lại.",
                _ => "Không thể đổi mật khẩu lúc này. Vui lòng thử lại sau."
            };
        }
        catch (UnauthorizedAccessException)
        {
            _logger.LogWarning("Unauthorized when changing password");
            ErrorMessage = "Phiên làm việc đã hết hạn, vui lòng đăng nhập lại.";
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error changing password");
            ErrorMessage = "Có lỗi xảy ra khi đổi mật khẩu. Vui lòng thử lại.";
        }
        finally
        {
            IsLoading = false;
        }
    }

    private async Task CancelAsync()
    {
        _logger.LogInformation("Change password cancelled");
        await Dispatcher.UIThread.InvokeAsync(() =>
        {
            CloseRequested?.Invoke(this, EventArgs.Empty);
        });
    }
}
