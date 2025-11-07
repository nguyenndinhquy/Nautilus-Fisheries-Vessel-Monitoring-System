using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Net.Http;
using System.Net.Http.Json;
using System.Text.Json;
using System.Threading.Tasks;
using System.Windows.Input;
using Avalonia.Threading;
using ReactiveUI;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Desktop.UI.Common.ViewModels;

namespace QuanLyTauCa.Desktop.UI.Features.Auth;

// DTOs
public class RegisterUserDto
{
    public string Username { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string Role { get; set; } = string.Empty;
}

public class UserRoleDto
{
    public string Value { get; set; } = string.Empty;
    public string Label { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
}

public class RegisterViewModel : ViewModelBase
{
    private readonly IApiClient _apiClient;
    private readonly ISecureStorageService _secureStorage;
    private readonly ILoggingService _logger;

    private string _username = "";
    private string _password = "";
    private string _confirmPassword = "";
    private bool _isPasswordVisible;
    private bool _isConfirmPasswordVisible;
    private string _email = "";
    private string _phone = "";
    private string _fullName = "";
    private UserRoleDto? _selectedRole;
    private string _errorMessage = "";
    private string _successMessage = "";
    private bool _isLoading;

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

    public string ConfirmPassword
    {
        get => _confirmPassword;
        set => this.RaiseAndSetIfChanged(ref _confirmPassword, value);
    }

    public bool IsConfirmPasswordVisible
    {
        get => _isConfirmPasswordVisible;
        set
        {
            if (this.RaiseAndSetIfChanged(ref _isConfirmPasswordVisible, value))
            {
                this.RaisePropertyChanged(nameof(ConfirmPasswordChar));
            }
        }
    }

    public char ConfirmPasswordChar => _isConfirmPasswordVisible ? '\0' : '●';

    public string Email
    {
        get => _email;
        set => this.RaiseAndSetIfChanged(ref _email, value);
    }

    public string Phone
    {
        get => _phone;
        set => this.RaiseAndSetIfChanged(ref _phone, value);
    }

    public string FullName
    {
        get => _fullName;
        set => this.RaiseAndSetIfChanged(ref _fullName, value);
    }

    public UserRoleDto? SelectedRole
    {
        get => _selectedRole;
        set => this.RaiseAndSetIfChanged(ref _selectedRole, value);
    }

    public new string ErrorMessage
    {
        get => _errorMessage;
        set => this.RaiseAndSetIfChanged(ref _errorMessage, value);
    }

    public string SuccessMessage
    {
        get => _successMessage;
        set => this.RaiseAndSetIfChanged(ref _successMessage, value);
    }

    public new bool IsLoading
    {
        get => _isLoading;
        set => this.RaiseAndSetIfChanged(ref _isLoading, value);
    }

    public ObservableCollection<UserRoleDto> Roles { get; } = new();

    public ICommand RegisterCommand { get; }
    public ICommand BackToLoginCommand { get; }

    public RegisterViewModel(
        IApiClient apiClient,
        ISecureStorageService secureStorage,
        ILoggingService logger)
    {
        _apiClient = apiClient;
        _secureStorage = secureStorage;
        _logger = logger;

        RegisterCommand = new AsyncCommand(RegisterAsync);
        BackToLoginCommand = new AsyncCommand(BackToLoginAsync);

        // Load fixed roles
        LoadRoles();
    }

    private void LoadRoles()
    {
        Roles.Clear();
        Roles.Add(new UserRoleDto { Value = "admin", Label = "Quản trị viên", Description = "Quản lý toàn bộ hệ thống" });
        Roles.Add(new UserRoleDto { Value = "government", Label = "Công chức", Description = "Công chức chính phủ" });
        Roles.Add(new UserRoleDto { Value = "fleet_owner", Label = "Chủ tàu", Description = "Chủ sở hữu đội tàu" });
        Roles.Add(new UserRoleDto { Value = "fisherman", Label = "Ngư dân", Description = "Thuyền viên/ngư dân" });
        
        // Set default to fisherman role
        SelectedRole = Roles.FirstOrDefault(r => r.Value == "fisherman");
    }

    private async Task RegisterAsync()
    {
        try
        {
            // Clear messages
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = "";
                SuccessMessage = "";
                IsLoading = true;
            });

            // Validate inputs
            if (string.IsNullOrWhiteSpace(Username))
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Vui lòng nhập tên đăng nhập";
                    IsLoading = false;
                });
                return;
            }

            if (string.IsNullOrWhiteSpace(Password))
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Vui lòng nhập mật khẩu";
                    IsLoading = false;
                });
                return;
            }

            if (Password.Length < 8)
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Mật khẩu phải có ít nhất 8 ký tự";
                    IsLoading = false;
                });
                return;
            }

            if (Password != ConfirmPassword)
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Mật khẩu xác nhận không khớp";
                    IsLoading = false;
                });
                return;
            }

            if (string.IsNullOrWhiteSpace(Email))
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Vui lòng nhập email";
                    IsLoading = false;
                });
                return;
            }

            if (!Email.Contains("@"))
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Email không hợp lệ";
                    IsLoading = false;
                });
                return;
            }

            if (string.IsNullOrWhiteSpace(Phone))
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Vui lòng nhập số điện thoại";
                    IsLoading = false;
                });
                return;
            }

            if (string.IsNullOrWhiteSpace(FullName))
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Vui lòng nhập họ và tên";
                    IsLoading = false;
                });
                return;
            }

            if (SelectedRole == null)
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Vui lòng chọn vai trò";
                    IsLoading = false;
                });
                return;
            }

            var registerDto = new RegisterUserDto
            {
                Username = Username.Trim(),
                Password = Password,
                Email = Email.Trim(),
                Phone = Phone.Trim(),
                FullName = FullName.Trim(),
                Role = SelectedRole.Value
            };

            var response = await _apiClient.PostAsync<RegisterResponse>("/api/auth/register", registerDto);

            if (response?.Success == true)
            {
                _logger.LogInformation($"User registered successfully: {Username}");
                
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    SuccessMessage = "Đăng ký thành công! Đang chuyển về trang đăng nhập...";
                    IsLoading = false;
                });

                // Wait 2 seconds then navigate to login
                await Task.Delay(2000);
                await BackToLoginAsync();
            }
            else
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = response?.Message ?? "Đăng ký thất bại";
                    IsLoading = false;
                });
            }
        }
        catch (HttpRequestException ex)
        {
            _logger.LogError(ex, "Network error during registration");
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = "Lỗi kết nối mạng. Vui lòng kiểm tra kết nối và thử lại.";
                IsLoading = false;
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Registration error");
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = ex.Message.Contains("đã tồn tại") || ex.Message.Contains("đã được đăng ký") 
                    ? ex.Message 
                    : "Đăng ký thất bại. Vui lòng thử lại.";
                IsLoading = false;
            });
        }
    }

    private async Task BackToLoginAsync()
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
                        var loginView = new QuanLyTauCa.Desktop.UI.Features.Authentication.LoginView
                        {
                            DataContext = new QuanLyTauCa.Desktop.UI.Features.Authentication.LoginViewModel(_apiClient, _secureStorage, _logger)
                        };
                        mainWindow.Content = loginView;
                    }
                }
                catch (Exception ex)
                {
                    _logger.LogError(ex, "Error navigating back to login");
                }
            });
        });
    }
}

// Response models
public class RegisterResponse
{
    public bool Success { get; set; }
    public RegisterData? Data { get; set; }
    public string? Message { get; set; }
}

public class RegisterData
{
    public string UserId { get; set; } = "";
    public string Username { get; set; } = "";
    public string Email { get; set; } = "";
    public string? FullName { get; set; }
    public string Role { get; set; } = "";
}
