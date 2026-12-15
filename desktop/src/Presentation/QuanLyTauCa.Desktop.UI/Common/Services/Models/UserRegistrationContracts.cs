namespace QuanLyTauCa.Desktop.UI.Common.Services.Models;

public class UserRegistrationForm
{
    public string Username { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public string ConfirmPassword { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public string? FullName { get; set; }
    public string Role { get; set; } = string.Empty;
    public bool IsActive { get; set; } = true;
}

public class UserRegistrationValidationResult
{
    public string? UsernameError { get; init; }
    public string? PasswordError { get; init; }
    public string? ConfirmPasswordError { get; init; }
    public string? EmailError { get; init; }
    public string? PhoneError { get; init; }
    public string? FullNameError { get; init; }
    public string? RoleError { get; init; }
    public string? SummaryError { get; init; }

    public bool IsValid =>
        string.IsNullOrWhiteSpace(UsernameError) &&
        string.IsNullOrWhiteSpace(PasswordError) &&
        string.IsNullOrWhiteSpace(ConfirmPasswordError) &&
        string.IsNullOrWhiteSpace(EmailError) &&
        string.IsNullOrWhiteSpace(PhoneError) &&
        string.IsNullOrWhiteSpace(FullNameError) &&
        string.IsNullOrWhiteSpace(RoleError);
}

