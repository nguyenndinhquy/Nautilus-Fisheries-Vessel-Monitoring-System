using System;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Windows.Input;
using Avalonia.Controls;
using Avalonia.Platform.Storage;
using Avalonia.Threading;
using ReactiveUI;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Models;
using QuanLyTauCa.Desktop.UI.Common.ViewModels;

namespace QuanLyTauCa.Desktop.UI.Features.Profile;

public class EditProfileViewModel : ReactiveObject
{
    private readonly ILoggingService _logger;
    private readonly IApiClient _apiClient;
    
    private string _fullName = string.Empty;
    private string _email = string.Empty;
    private string _phone = string.Empty;
    private string? _username;
    private string? _role;
    private string? _avatarUrl;
    private byte[]? _avatarData;
    private string? _avatarFileName;
    private bool _isLoading;
    private string? _errorMessage;
    private string? _successMessage;

    public string FullName
    {
        get => _fullName;
        set => this.RaiseAndSetIfChanged(ref _fullName, value);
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

    public string? Username
    {
        get => _username;
        set => this.RaiseAndSetIfChanged(ref _username, value);
    }

    public string? Role
    {
        get => _role;
        set => this.RaiseAndSetIfChanged(ref _role, value);
    }

    public string? AvatarUrl
    {
        get => _avatarUrl;
        set => this.RaiseAndSetIfChanged(ref _avatarUrl, value);
    }

    public byte[]? AvatarData
    {
        get => _avatarData;
        set => this.RaiseAndSetIfChanged(ref _avatarData, value);
    }

    public string? AvatarFileName
    {
        get => _avatarFileName;
        set => this.RaiseAndSetIfChanged(ref _avatarFileName, value);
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

    public ICommand ChangeAvatarCommand { get; }
    public ICommand SaveCommand { get; }
    public ICommand CancelCommand { get; }

    public event EventHandler? CloseRequested;
    public event EventHandler? ProfileUpdated;

    public EditProfileViewModel(ILoggingService logger, IApiClient apiClient)
    {
        _logger = logger;
        _apiClient = apiClient;

        ChangeAvatarCommand = new AsyncCommand(ChangeAvatarAsync);
        SaveCommand = new AsyncCommand(SaveAsync);
        CancelCommand = new AsyncCommand(CancelAsync);
    }

    public void LoadUserProfile(string username, string email, string fullName, string phone, string role, string? avatarUrl)
    {
        Username = username;
        Email = email;
        FullName = fullName;
        Phone = phone;
        
        // Format role: convert code (admin, government, fleet_owner, fisherman) to Vietnamese display text
        Role = role switch
        {
            "admin" => "Quản trị viên",
            "government" => "Cơ quan chính phủ",
            "fleet_owner" => "Chủ đội tàu",
            "fisherman" => "Ngư dân",
            _ => role // Fallback to original if not matched
        };
        
        AvatarUrl = avatarUrl;
        
        _logger.LogInformation("Loaded user profile for editing: {Username} (Phone: {Phone})", username, phone);
    }

    private async Task ChangeAvatarAsync()
    {
        try
        {
            _logger.LogInformation("Opening file picker for avatar selection");

            var topLevel = Avalonia.Application.Current?.ApplicationLifetime is Avalonia.Controls.ApplicationLifetimes.IClassicDesktopStyleApplicationLifetime desktop
                ? desktop.MainWindow
                : null;
            
            if (topLevel == null) return;

            var files = await topLevel.StorageProvider.OpenFilePickerAsync(new FilePickerOpenOptions
            {
                Title = "Chọn ảnh đại diện",
                AllowMultiple = false,
                FileTypeFilter = new[]
                {
                    new FilePickerFileType("Images")
                    {
                        Patterns = new[] { "*.jpg", "*.jpeg", "*.png" },
                        MimeTypes = new[] { "image/jpeg", "image/png" }
                    }
                }
            });

            if (files.Count > 0)
            {
                var file = files[0];
                await using var stream = await file.OpenReadAsync();
                
                // Check file size (max 5MB)
                if (stream.Length > 5 * 1024 * 1024)
                {
                    ErrorMessage = "Kích thước ảnh không được vượt quá 5MB";
                    _logger.LogWarning("Avatar file too large: {Size}MB", stream.Length / 1024.0 / 1024.0);
                    return;
                }

                // Read file data
                using var memoryStream = new MemoryStream();
                await stream.CopyToAsync(memoryStream);
                AvatarData = memoryStream.ToArray();
                AvatarFileName = file.Name;

                // Create temporary URL for preview
                AvatarUrl = $"data:image/jpeg;base64,{Convert.ToBase64String(AvatarData)}";
                
                ErrorMessage = null;
                _logger.LogInformation("Avatar selected successfully, size: {Size}KB", AvatarData.Length / 1024.0);
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error selecting avatar");
            ErrorMessage = $"Lỗi chọn ảnh: {ex.Message}";
        }
    }

    private async Task SaveAsync()
    {
        ErrorMessage = null;
        SuccessMessage = null;

        // Validation
        if (string.IsNullOrWhiteSpace(FullName))
        {
            ErrorMessage = "Vui lòng nhập họ và tên";
            return;
        }

        if (string.IsNullOrWhiteSpace(Email))
        {
            ErrorMessage = "Vui lòng nhập email";
            return;
        }

        if (!IsValidEmail(Email))
        {
            ErrorMessage = "Email không hợp lệ";
            return;
        }

        if (string.IsNullOrWhiteSpace(Phone))
        {
            ErrorMessage = "Vui lòng nhập số điện thoại";
            return;
        }

        if (!IsValidPhone(Phone))
        {
            ErrorMessage = "Số điện thoại không hợp lệ (10-11 số)";
            return;
        }

        try
        {
            IsLoading = true;
            _logger.LogInformation("Saving profile for user: {Username}", Username ?? "unknown");
            var updateRequest = new UpdateUserProfileRequest
            {
                FullName = FullName,
                Email = Email,
                Phone = Phone
            };

            var updateResponse = await _apiClient.UpdateUserProfileAsync(updateRequest);

            if (!updateResponse.Success)
            {
                ErrorMessage = string.IsNullOrWhiteSpace(updateResponse.Message)
                    ? "Không thể cập nhật thông tin lúc này. Vui lòng thử lại sau."
                    : updateResponse.Message;
                return;
            }

            // Update UI với dữ liệu từ API response
            if (updateResponse.Data != null)
            {
                FullName = updateResponse.Data.FullName ?? FullName;
                Email = updateResponse.Data.Email ?? Email;
                Phone = updateResponse.Data.Phone ?? Phone;
                _logger.LogInformation("User profile fields updated from API response");
            }

            if (AvatarData is { Length: > 0 })
            {
                using var stream = new MemoryStream(AvatarData);
                var avatarResponse = await _apiClient.UploadAvatarAsync(
                    stream,
                    string.IsNullOrWhiteSpace(AvatarFileName) ? "avatar.jpg" : AvatarFileName!,
                    cancellationToken: default);

                if (!avatarResponse.Success)
                {
                    ErrorMessage = string.IsNullOrWhiteSpace(avatarResponse.Message)
                        ? "Không thể tải ảnh đại diện."
                        : avatarResponse.Message;
                    return;
                }

                AvatarUrl = avatarResponse.Data?.AvatarUrl ?? AvatarUrl;
            }

            SuccessMessage = string.IsNullOrWhiteSpace(updateResponse.Message)
                ? "Cập nhật thông tin thành công!"
                : updateResponse.Message;

            _logger.LogInformation("Profile updated successfully");

            await Task.Delay(1200);

            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ProfileUpdated?.Invoke(this, EventArgs.Empty);
                CloseRequested?.Invoke(this, EventArgs.Empty);
            });
        }
        catch (HttpRequestException httpEx)
        {
            _logger.LogError(httpEx, "HTTP error updating profile");

            var statusCode = HttpStatusCode.InternalServerError;
            if (httpEx.Data.Contains("StatusCode") && httpEx.Data["StatusCode"] is int statusCodeValue)
            {
                statusCode = (HttpStatusCode)statusCodeValue;
            }

            ErrorMessage = statusCode switch
            {
                HttpStatusCode.BadRequest => "Thông tin nhập vào không hợp lệ. Vui lòng kiểm tra lại.",
                HttpStatusCode.Conflict => "Email hoặc số điện thoại đã được sử dụng.",
                HttpStatusCode.Unauthorized => "Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.",
                _ => httpEx.Message
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error saving profile");
            ErrorMessage = "Có lỗi xảy ra khi cập nhật thông tin. Vui lòng thử lại.";
        }
        finally
        {
            IsLoading = false;
        }
    }

    private async Task CancelAsync()
    {
        _logger.LogInformation("Edit profile cancelled");
        await Dispatcher.UIThread.InvokeAsync(() =>
        {
            CloseRequested?.Invoke(this, EventArgs.Empty);
        });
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

    private bool IsValidPhone(string phone)
    {
        var digits = new string(phone.Where(char.IsDigit).ToArray());
        return digits.Length >= 10 && digits.Length <= 11;
    }
}
