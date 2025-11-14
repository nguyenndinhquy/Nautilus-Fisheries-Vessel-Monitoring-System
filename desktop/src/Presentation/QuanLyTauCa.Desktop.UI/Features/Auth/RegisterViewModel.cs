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
using QuanLyTauCa.Desktop.UI.Common.Services;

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
    private readonly INavigationService _navigationService;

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
        set
        {
            this.RaiseAndSetIfChanged(ref _password, value);
            
            // Calculate password strength when password changes
            PasswordStrength = CalculatePasswordStrength(value);
            
            // Validate password if not empty
            if (!string.IsNullOrWhiteSpace(value))
            {
                ValidatePassword();
            }
            
            // Also revalidate confirm password if it's not empty
            if (!string.IsNullOrWhiteSpace(ConfirmPassword))
            {
                ValidateConfirmPassword();
            }
        }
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
        set
        {
            this.RaiseAndSetIfChanged(ref _confirmPassword, value);
            
            // Validate confirm password if not empty
            if (!string.IsNullOrWhiteSpace(value))
            {
                ValidateConfirmPassword();
            }
        }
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

    // Validation error properties
    private string _usernameError = "";
    private string _emailError = "";
    private string _phoneError = "";
    private string _fullNameError = "";
    private string _passwordError = "";
    private string _confirmPasswordError = "";
    private string _roleError = "";
    private int _passwordStrength = 0;

    public string UsernameError
    {
        get => _usernameError;
        set => this.RaiseAndSetIfChanged(ref _usernameError, value);
    }

    public string EmailError
    {
        get => _emailError;
        set => this.RaiseAndSetIfChanged(ref _emailError, value);
    }

    public string PhoneError
    {
        get => _phoneError;
        set => this.RaiseAndSetIfChanged(ref _phoneError, value);
    }

    public string FullNameError
    {
        get => _fullNameError;
        set => this.RaiseAndSetIfChanged(ref _fullNameError, value);
    }

    public string PasswordError
    {
        get => _passwordError;
        set => this.RaiseAndSetIfChanged(ref _passwordError, value);
    }

    public string ConfirmPasswordError
    {
        get => _confirmPasswordError;
        set => this.RaiseAndSetIfChanged(ref _confirmPasswordError, value);
    }

    public string RoleError
    {
        get => _roleError;
        set => this.RaiseAndSetIfChanged(ref _roleError, value);
    }

    public int PasswordStrength
    {
        get => _passwordStrength;
        set => this.RaiseAndSetIfChanged(ref _passwordStrength, value);
    }

    public ObservableCollection<UserRoleDto> Roles { get; } = new();

    public ICommand RegisterCommand { get; }
    public ICommand BackToLoginCommand { get; }

    public RegisterViewModel(
        IApiClient apiClient,
        ISecureStorageService secureStorage,
        ILoggingService logger,
        INavigationService navigationService)
    {
        _apiClient = apiClient;
        _secureStorage = secureStorage;
        _logger = logger;
        _navigationService = navigationService;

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

            // Run all validations
            bool isUsernameValid = await ValidateUsernameAsync();
            bool isEmailValid = await ValidateEmailAsync();
            bool isPhoneValid = ValidatePhone();
            bool isFullNameValid = ValidateFullName();
            bool isPasswordValid = ValidatePassword();
            bool isConfirmPasswordValid = ValidateConfirmPassword();
            bool isRoleValid = ValidateRole();

            // Check if all validations passed
            if (!isUsernameValid || !isEmailValid || !isPhoneValid || 
                !isFullNameValid || !isPasswordValid || !isConfirmPasswordValid || !isRoleValid)
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Vui lòng kiểm tra lại các thông tin đã nhập";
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
                Role = SelectedRole!.Value
            };

            // Use the new RegisterAsync method
            var response = await _apiClient.RegisterAsync<RegisterResponse>(registerDto);

            if (response?.Success == true && response.Data != null)
            {
                _logger.LogInformation($"User registered successfully: {Username}");
                
                // Auto-login: Try to get tokens from the response
                // The backend should return tokens in the response for auto-login
                // For now, we'll navigate to login as tokens structure needs verification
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
            _logger.LogError(ex, "HTTP error during registration");
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                // Use backend error message if available
                ErrorMessage = ex.Message;
                IsLoading = false;
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Registration error");
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = ex.Message;
                IsLoading = false;
            });
        }
    }

    private async Task<bool> ValidateUsernameAsync()
    {
        if (string.IsNullOrWhiteSpace(Username))
        {
            UsernameError = "Tên đăng nhập không được để trống";
            return false;
        }

        if (Username.Length < 3)
        {
            UsernameError = "Tên đăng nhập phải có ít nhất 3 ký tự";
            return false;
        }

        if (Username.Length > 50)
        {
            UsernameError = "Tên đăng nhập không được quá 50 ký tự";
            return false;
        }

        try
        {
            bool exists = await _apiClient.CheckUsernameExistsAsync(Username);
            if (exists)
            {
                UsernameError = "Tên đăng nhập đã tồn tại";
                return false;
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error checking username availability");
            // Don't block registration if check fails
        }

        UsernameError = "";
        return true;
    }

    private async Task<bool> ValidateEmailAsync()
    {
        if (string.IsNullOrWhiteSpace(Email))
        {
            EmailError = "Email không được để trống";
            return false;
        }

        if (!Email.Contains("@") || !Email.Contains("."))
        {
            EmailError = "Email không hợp lệ";
            return false;
        }

        try
        {
            bool exists = await _apiClient.CheckEmailExistsAsync(Email);
            if (exists)
            {
                EmailError = "Email đã được sử dụng";
                return false;
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error checking email availability");
            // Don't block registration if check fails
        }

        EmailError = "";
        return true;
    }

    private bool ValidatePhone()
    {
        if (string.IsNullOrWhiteSpace(Phone))
        {
            PhoneError = "Số điện thoại không được để trống";
            return false;
        }

        if (Phone.Length < 10)
        {
            PhoneError = "Số điện thoại phải có ít nhất 10 số";
            return false;
        }

        PhoneError = "";
        return true;
    }

    private bool ValidateFullName()
    {
        if (string.IsNullOrWhiteSpace(FullName))
        {
            FullNameError = "Họ và tên không được để trống";
            return false;
        }

        if (FullName.Length < 2)
        {
            FullNameError = "Họ và tên phải có ít nhất 2 ký tự";
            return false;
        }

        FullNameError = "";
        return true;
    }

    private bool ValidatePassword()
    {
        if (string.IsNullOrWhiteSpace(Password))
        {
            PasswordError = "Mật khẩu không được để trống";
            return false;
        }

        if (Password.Length < 8)
        {
            PasswordError = "Mật khẩu phải có ít nhất 8 ký tự";
            return false;
        }

        if (Password.Length > 100)
        {
            PasswordError = "Mật khẩu không được quá 100 ký tự";
            return false;
        }

        // Calculate password strength
        PasswordStrength = CalculatePasswordStrength(Password);

        PasswordError = "";
        return true;
    }

    private bool ValidateConfirmPassword()
    {
        if (string.IsNullOrWhiteSpace(ConfirmPassword))
        {
            ConfirmPasswordError = "Vui lòng xác nhận mật khẩu";
            return false;
        }

        if (Password != ConfirmPassword)
        {
            ConfirmPasswordError = "Mật khẩu xác nhận không khớp";
            return false;
        }

        ConfirmPasswordError = "";
        return true;
    }

    private bool ValidateRole()
    {
        if (SelectedRole == null)
        {
            RoleError = "Vui lòng chọn vai trò";
            return false;
        }

        RoleError = "";
        return true;
    }

    private int CalculatePasswordStrength(string password)
    {
        if (string.IsNullOrWhiteSpace(password)) return 0;

        int strength = 0;

        // Length check
        if (password.Length >= 8) strength++;
        if (password.Length >= 12) strength++;

        // Contains lowercase
        if (password.Any(char.IsLower)) strength++;

        // Contains uppercase
        if (password.Any(char.IsUpper)) strength++;

        // Contains digit
        if (password.Any(char.IsDigit)) strength++;

        // Contains special character
        if (password.Any(c => !char.IsLetterOrDigit(c))) strength++;

        // Normalize to 0-4 scale
        if (strength >= 6) return 4; // Very strong
        if (strength >= 5) return 3; // Strong
        if (strength >= 3) return 2; // Medium
        if (strength >= 2) return 1; // Weak
        return 0; // Very weak
    }

    private async Task BackToLoginAsync()
    {
        // Use navigation service to navigate back to login
        // This ensures LoginCompleted event handler is properly attached
        await Task.Run(() =>
        {
            _navigationService.NavigateToLogin();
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
