using System;
using System.Threading.Tasks;
using System.Windows.Input;
using Avalonia.Threading;
using QuanLyTauCa.Application.Common.Interfaces;

namespace QuanLyTauCa.Desktop.UI.Features.Auth
{
    public class ForgotPasswordViewModel
    {
        private readonly IApiClient _apiClient;
        private readonly ISecureStorageService _secureStorage;
        private readonly ILoggingService _logger;

        public ICommand BackCommand { get; }

        public ForgotPasswordViewModel(
            IApiClient apiClient,
            ISecureStorageService secureStorage,
            ILoggingService logger)
        {
            _apiClient = apiClient;
            _secureStorage = secureStorage;
            _logger = logger;

            BackCommand = new AsyncCommand(HandleBackAsync);
        }

        private async Task HandleBackAsync()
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
                            var loginView = new Authentication.LoginView
                            {
                                DataContext = new Authentication.LoginViewModel(_apiClient, _secureStorage, _logger)
                            };
                            mainWindow.Content = loginView;
                        }
                    }
                    catch (Exception ex)
                    {
                        _logger.LogError(ex, "Error navigating back to login from forgot password");
                    }
                });
            });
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
