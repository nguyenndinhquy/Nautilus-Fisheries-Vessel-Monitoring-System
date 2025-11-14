using System;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Windows.Input;
using Avalonia.Threading;
using ReactiveUI;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Models;
using QuanLyTauCa.Desktop.UI.Common.ViewModels;

namespace QuanLyTauCa.Desktop.UI.Features.UserProfile;

public class UserProfileViewModel : ViewModelBase
{
    private readonly IApiClient _apiClient;
    private readonly ISecureStorageService _secureStorage;
    private readonly ILoggingService _logger;

    private string _userId = "";
    private string _username = "";
    private string _email = "";
    private string _phone = "";
    private string _fullName = "";
    private string _avatarUrl = "";
    private string _role = "";
    private bool _isEditMode;
    private bool _isChangingPassword;
    private string _currentPassword = "";
    private string _newPassword = "";
    private string _confirmNewPassword = "";
    private string _successMessage = "";

    public string UserId
    {
        get => _userId;
        set => this.RaiseAndSetIfChanged(ref _userId, value);
    }

    public string Username
    {
        get => _username;
        set => this.RaiseAndSetIfChanged(ref _username, value);
    }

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

    public string AvatarUrl
    {
        get => _avatarUrl;
        set => this.RaiseAndSetIfChanged(ref _avatarUrl, value);
    }

    public string Role
    {
        get => _role;
        set => this.RaiseAndSetIfChanged(ref _role, value);
    }

    public bool IsEditMode
    {
        get => _isEditMode;
        set => this.RaiseAndSetIfChanged(ref _isEditMode, value);
    }

    public bool IsChangingPassword
    {
        get => _isChangingPassword;
        set => this.RaiseAndSetIfChanged(ref _isChangingPassword, value);
    }

    public string CurrentPassword
    {
        get => _currentPassword;
        set => this.RaiseAndSetIfChanged(ref _currentPassword, value);
    }

    public string NewPassword
    {
        get => _newPassword;
        set => this.RaiseAndSetIfChanged(ref _newPassword, value);
    }

    public string ConfirmNewPassword
    {
        get => _confirmNewPassword;
        set => this.RaiseAndSetIfChanged(ref _confirmNewPassword, value);
    }

    public string SuccessMessage
    {
        get => _successMessage;
        set => this.RaiseAndSetIfChanged(ref _successMessage, value);
    }

    public ICommand EditCommand { get; }
    public ICommand SaveCommand { get; }
    public ICommand CancelCommand { get; }
    public ICommand ChangePasswordCommand { get; }
    public ICommand SavePasswordCommand { get; }
    public ICommand CancelPasswordCommand { get; }
    public ICommand BackCommand { get; }

    public UserProfileViewModel(
        IApiClient apiClient,
        ISecureStorageService secureStorage,
        ILoggingService logger)
    {
        _apiClient = apiClient;
        _secureStorage = secureStorage;
        _logger = logger;

        EditCommand = new AsyncCommand(EnableEditModeAsync);
        SaveCommand = new AsyncCommand(SaveProfileAsync);
        CancelCommand = new AsyncCommand(CancelEditAsync);
        ChangePasswordCommand = new AsyncCommand(EnablePasswordChangeAsync);
        SavePasswordCommand = new AsyncCommand(SavePasswordAsync);
        CancelPasswordCommand = new AsyncCommand(CancelPasswordChangeAsync);
        BackCommand = new AsyncCommand(BackToVesselListAsync);

        _ = LoadUserProfileAsync();
    }

    private async Task LoadUserProfileAsync()
    {
        try
        {
            await Dispatcher.UIThread.InvokeAsync(() => IsLoading = true);

            var response = await _apiClient.GetCurrentUserProfileAsync();

            if (response.Success && response.Data != null)
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    UserId = response.Data.UserId ?? "";
                    Username = response.Data.Username ?? "";
                    Email = response.Data.Email ?? "";
                    Phone = response.Data.Phone ?? "";
                    FullName = response.Data.FullName ?? "";
                    AvatarUrl = response.Data.AvatarUrl ?? "";
                    Role = GetRoleLabel(response.Data.Role ?? "");
                });
            }
        }
        catch (HttpRequestException httpEx)
        {
            _logger.LogError(httpEx, "HTTP error loading user profile");
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = httpEx.StatusCode == HttpStatusCode.Unauthorized
                    ? "Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại."
                    : "Không thể tải thông tin người dùng";
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to load user profile");
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = "Không thể tải thông tin người dùng";
            });
        }
        finally
        {
            await Dispatcher.UIThread.InvokeAsync(() => IsLoading = false);
        }
    }

    private async Task EnableEditModeAsync()
    {
        await Dispatcher.UIThread.InvokeAsync(() => IsEditMode = true);
    }

    private async Task SaveProfileAsync()
    {
        try
        {
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = "";
                IsLoading = true;
            });

            var updateDto = new UpdateUserProfileRequest
            {
                Email = Email,
                Phone = Phone,
                FullName = FullName
            };

            var response = await _apiClient.UpdateUserProfileAsync(updateDto);

            if (response.Success)
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    IsEditMode = false;
                    SuccessMessage = "Cập nhật thông tin thành công!";
                });

                await Task.Delay(2000);
                await Dispatcher.UIThread.InvokeAsync(() => SuccessMessage = "");
            }
            else
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = string.IsNullOrWhiteSpace(response.Message)
                        ? "Cập nhật thất bại"
                        : response.Message;
                });
            }
        }
        catch (HttpRequestException httpEx)
        {
            _logger.LogError(httpEx, "HTTP error updating profile");
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = httpEx.StatusCode switch
                {
                    HttpStatusCode.BadRequest => "Dữ liệu không hợp lệ. Vui lòng kiểm tra và thử lại.",
                    HttpStatusCode.Conflict => "Email hoặc số điện thoại đã được sử dụng.",
                    HttpStatusCode.Unauthorized => "Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.",
                    _ => "Lỗi khi cập nhật thông tin"
                };
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to update profile");
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = ex.Message.Contains("đã được sử dụng")
                    ? ex.Message
                    : "Lỗi khi cập nhật thông tin";
            });
        }
        finally
        {
            await Dispatcher.UIThread.InvokeAsync(() => IsLoading = false);
        }
    }

    private async Task CancelEditAsync()
    {
        await LoadUserProfileAsync();
        await Dispatcher.UIThread.InvokeAsync(() => IsEditMode = false);
    }

    private async Task EnablePasswordChangeAsync()
    {
        await Dispatcher.UIThread.InvokeAsync(() =>
        {
            IsChangingPassword = true;
            CurrentPassword = "";
            NewPassword = "";
            ConfirmNewPassword = "";
            ErrorMessage = "";
        });
    }

    private async Task SavePasswordAsync()
    {
        try
        {
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = "";
                IsLoading = true;
            });

            // Validation
            if (string.IsNullOrWhiteSpace(CurrentPassword))
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Vui lòng nhập mật khẩu hiện tại";
                    IsLoading = false;
                });
                return;
            }

            if (string.IsNullOrWhiteSpace(NewPassword))
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Vui lòng nhập mật khẩu mới";
                    IsLoading = false;
                });
                return;
            }

            if (NewPassword.Length < 8)
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Mật khẩu mới phải có ít nhất 8 ký tự";
                    IsLoading = false;
                });
                return;
            }

            if (NewPassword != ConfirmNewPassword)
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Mật khẩu xác nhận không khớp";
                    IsLoading = false;
                });
                return;
            }

            var response = await _apiClient.ChangePasswordAsync(CurrentPassword, NewPassword);

            if (response.Success)
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    IsChangingPassword = false;
                    CurrentPassword = "";
                    NewPassword = "";
                    ConfirmNewPassword = "";
                    SuccessMessage = "Đổi mật khẩu thành công!";
                });

                await Task.Delay(2000);
                await Dispatcher.UIThread.InvokeAsync(() => SuccessMessage = "");
            }
            else
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = string.IsNullOrWhiteSpace(response.Message)
                        ? "Đổi mật khẩu thất bại"
                        : response.Message;
                });
            }
        }
        catch (HttpRequestException ex)
        {
            _logger.LogError(ex, "Failed to change password");
            var statusCode = HttpStatusCode.InternalServerError;
            if (ex.Data.Contains("StatusCode") && ex.Data["StatusCode"] is int statusCodeValue)
            {
                statusCode = (HttpStatusCode)statusCodeValue;
            }

            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = statusCode switch
                {
                    HttpStatusCode.BadRequest => "Mật khẩu hiện tại không chính xác hoặc mật khẩu mới không hợp lệ.",
                    HttpStatusCode.Unauthorized => "Phiên làm việc đã hết hạn. Vui lòng đăng nhập lại.",
                    _ => "Lỗi khi đổi mật khẩu"
                };
            });
    }
        finally
        {
            await Dispatcher.UIThread.InvokeAsync(() => IsLoading = false);
        }
    }

    private async Task CancelPasswordChangeAsync()
    {
        await Dispatcher.UIThread.InvokeAsync(() =>
        {
            IsChangingPassword = false;
            CurrentPassword = "";
            NewPassword = "";
            ConfirmNewPassword = "";
            ErrorMessage = "";
        });
    }

    private async Task BackToVesselListAsync()
    {
        await Dispatcher.UIThread.InvokeAsync(() =>
        {
            var mainWindow = Avalonia.Application.Current?.ApplicationLifetime 
                is Avalonia.Controls.ApplicationLifetimes.IClassicDesktopStyleApplicationLifetime desktop 
                ? desktop.MainWindow as Views.MainWindow 
                : null;

            if (mainWindow != null)
            {
                var vesselListView = new Features.Vessels.VesselListView();
                mainWindow.Content = vesselListView;
            }
        });
    }

    private string GetRoleLabel(string role)
    {
        return role switch
        {
            "admin" => "Quản trị viên",
            "government" => "Công chức",
            "fleet_owner" => "Chủ tàu",
            "fisherman" => "Ngư dân",
            _ => role
        };
    }
}
