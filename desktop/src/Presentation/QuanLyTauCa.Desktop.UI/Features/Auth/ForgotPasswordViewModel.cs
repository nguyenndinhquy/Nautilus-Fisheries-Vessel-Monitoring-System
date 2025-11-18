using System;
using System.ComponentModel;
using System.Runtime.CompilerServices;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Input;
using Avalonia.Threading;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Interfaces.Services;
using QuanLyTauCa.Desktop.UI.Common.ViewModels;
using QuanLyTauCa.Desktop.UI.Common.Services;

namespace QuanLyTauCa.Desktop.UI.Features.Auth
{
    public class ForgotPasswordViewModel : INotifyPropertyChanged
    {
        private readonly IAuthService _authService;
        private readonly ISecureStorageService _secureStorage;
        private readonly ILoggingService _logger;
        private readonly INavigationService _navigationService;

        private string _email = "";
        private bool _isLoading;
        private string? _errorMessage;
        private string? _successMessage;

        public string Email
        {
            get => _email;
            set
            {
                _email = value;
                OnPropertyChanged();
                ErrorMessage = null;
                SuccessMessage = null;
            }
        }

        public bool IsLoading
        {
            get => _isLoading;
            set
            {
                _isLoading = value;
                OnPropertyChanged();
            }
        }

        public string? ErrorMessage
        {
            get => _errorMessage;
            set
            {
                _errorMessage = value;
                OnPropertyChanged();
            }
        }

        public string? SuccessMessage
        {
            get => _successMessage;
            set
            {
                _successMessage = value;
                OnPropertyChanged();
            }
        }

        public ICommand BackCommand { get; }
        public ICommand SendResetEmailCommand { get; }

        public ForgotPasswordViewModel(
            IAuthService authService,
            ISecureStorageService secureStorage,
            ILoggingService logger,
            INavigationService navigationService)
        {
            _authService = authService;
            _secureStorage = secureStorage;
            _logger = logger;
            _navigationService = navigationService;

            BackCommand = new AsyncCommand(HandleBackAsync);
            SendResetEmailCommand = new AsyncCommand(SendResetEmailAsync);
        }

        private async Task SendResetEmailAsync()
        {
            // Validate email
            if (string.IsNullOrWhiteSpace(Email))
            {
                ErrorMessage = "Vui lòng nhập địa chỉ email";
                return;
            }

            if (!IsValidEmail(Email))
            {
                ErrorMessage = "Địa chỉ email không hợp lệ";
                return;
            }

            IsLoading = true;
            ErrorMessage = null;
            SuccessMessage = null;

            try
            {
                var response = await _authService.ForgotPasswordAsync(Email, CancellationToken.None); // TODO: Pass actual CancellationToken

                if (response.Success)
                {
                    SuccessMessage = response.Message ?? "Yêu cầu đặt lại mật khẩu đã được gửi. Vui lòng kiểm tra email của bạn.";
                    _logger.LogInformation("Password reset email sent for: {Email}", Email);
                }
                else
                {
                    ErrorMessage = response.Message ?? "Không thể gửi yêu cầu đặt lại mật khẩu. Vui lòng thử lại.";
                    _logger.LogWarning("Failed to send password reset email for: {Email}. Message: {Message}", Email, response.Message ?? "N/A");
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error sending reset email");
                ErrorMessage = "Đã xảy ra lỗi. Vui lòng thử lại sau.";
            }
            finally
            {
                IsLoading = false;
            }
        }

        private bool IsValidEmail(string email)
        {
            try
            {
                var addr = new System.Net.Mail.MailAddress(email);
                return addr.Address == email;
            }
            catch
            {
                return false;
            }
        }

        private async Task HandleBackAsync()
        {
            // Use navigation service to navigate back to login
            await Task.Run(() =>
            {
                _navigationService.NavigateToLogin();
            });
        }

        public event PropertyChangedEventHandler? PropertyChanged;

        protected virtual void OnPropertyChanged([CallerMemberName] string? propertyName = null)
        {
            PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(propertyName));
        }
    }

}
