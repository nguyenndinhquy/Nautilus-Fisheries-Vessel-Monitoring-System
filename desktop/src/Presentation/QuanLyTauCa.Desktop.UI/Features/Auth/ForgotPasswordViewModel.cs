using System;
using System.ComponentModel;
using System.Runtime.CompilerServices;
using System.Threading.Tasks;
using System.Windows.Input;
using Avalonia.Threading;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Desktop.UI.Common.Services;

namespace QuanLyTauCa.Desktop.UI.Features.Auth
{
    public class ForgotPasswordViewModel : INotifyPropertyChanged
    {
        private readonly IApiClient _apiClient;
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
            IApiClient apiClient,
            ISecureStorageService secureStorage,
            ILoggingService logger,
            INavigationService navigationService)
        {
            _apiClient = apiClient;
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
                // Simulate API call delay
                await Task.Delay(1000);

                // Show under development message
                ErrorMessage = "Chức năng lấy lại mật khẩu qua email đang được phát triển. Vui lòng liên hệ quản trị viên để được hỗ trợ.";
                
                _logger.LogInformation("Password reset requested for email: {Email}", Email);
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

    // Simple async command implementation
    internal class AsyncCommand : ICommand
    {
        private readonly Func<Task> _execute;
        private bool _isExecuting;

        public AsyncCommand(Func<Task> execute)
        {
            _execute = execute;
        }

        public event EventHandler? CanExecuteChanged;

        public bool CanExecute(object? parameter) => !_isExecuting;

        public async void Execute(object? parameter)
        {
            if (_isExecuting) return;

            _isExecuting = true;
            RaiseCanExecuteChanged();

            try
            {
                await _execute();
            }
            finally
            {
                _isExecuting = false;
                RaiseCanExecuteChanged();
            }
        }

        private void RaiseCanExecuteChanged()
        {
            Dispatcher.UIThread.Post(() => CanExecuteChanged?.Invoke(this, EventArgs.Empty));
        }
    }
}
