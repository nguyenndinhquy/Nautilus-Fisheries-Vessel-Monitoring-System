using System;
using System.Security.Cryptography;
using System.Threading;
using System.Threading.Tasks;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Desktop.UI.Common.Services.Models;
using QuanLyTauCa.Desktop.UI.Common.Validation;

namespace QuanLyTauCa.Desktop.UI.Common.Services;

public class UserRegistrationWorkflow : IUserRegistrationWorkflow
{
    private readonly IApiClient _apiClient;
    private readonly ILoggingService _logger;

    public UserRegistrationWorkflow(IApiClient apiClient, ILoggingService logger)
    {
        _apiClient = apiClient;
        _logger = logger;
    }

    public async Task<UserRegistrationValidationResult> ValidateAsync(
        UserRegistrationForm form,
        bool includeUniquenessChecks = true,
        string? existingUserId = null,
        CancellationToken cancellationToken = default)
    {
        var usernameError = UserRegistrationRules.ValidateUsername(form.Username);
        var passwordError = UserRegistrationRules.ValidatePassword(form.Password);
        var confirmPasswordError = UserRegistrationRules.ValidateConfirmPassword(form.Password, form.ConfirmPassword);
        var emailError = UserRegistrationRules.ValidateEmail(form.Email);
        var phoneError = UserRegistrationRules.ValidatePhone(form.Phone);
        var fullNameError = UserRegistrationRules.ValidateFullName(form.FullName);
    var roleError = UserRegistrationRules.ValidateRole(form.Role);

        if (includeUniquenessChecks && string.IsNullOrEmpty(existingUserId))
        {
            if (string.IsNullOrWhiteSpace(usernameError))
            {
                var usernameExists = await _apiClient.CheckUsernameExistsAsync(form.Username.Trim(), cancellationToken);
                if (usernameExists)
                {
                    usernameError = "Tên đăng nhập đã tồn tại";
                }
            }

            if (string.IsNullOrWhiteSpace(emailError))
            {
                var emailExists = await _apiClient.CheckEmailExistsAsync(form.Email.Trim(), cancellationToken);
                if (emailExists)
                {
                    emailError = "Email đã được sử dụng";
                }
            }
        }

        var hasError = !string.IsNullOrWhiteSpace(usernameError)
            || !string.IsNullOrWhiteSpace(passwordError)
            || !string.IsNullOrWhiteSpace(confirmPasswordError)
            || !string.IsNullOrWhiteSpace(emailError)
            || !string.IsNullOrWhiteSpace(phoneError)
            || !string.IsNullOrWhiteSpace(fullNameError)
            || !string.IsNullOrWhiteSpace(roleError);

        return new UserRegistrationValidationResult
        {
            UsernameError = usernameError,
            PasswordError = passwordError,
            ConfirmPasswordError = confirmPasswordError,
            EmailError = emailError,
            PhoneError = phoneError,
            FullNameError = fullNameError,
            RoleError = roleError,
            SummaryError = hasError ? "Vui lòng kiểm tra lại các thông tin đã nhập" : null
        };
    }

    public async Task<string> GenerateUsernameAsync(string? prefix = null, CancellationToken cancellationToken = default)
    {
        var normalizedPrefix = string.IsNullOrWhiteSpace(prefix) ? "TG" : prefix.Trim().ToUpperInvariant();

        for (var attempt = 0; attempt < 10; attempt++)
        {
            var candidate = CreateCandidate(normalizedPrefix);
            if (!await _apiClient.CheckUsernameExistsAsync(candidate, cancellationToken))
            {
                return candidate;
            }
        }

        return CreateCandidate(normalizedPrefix);
    }

    private static string CreateCandidate(string prefix)
    {
        var randomNumber = RandomNumberGenerator.GetInt32(10000, 99999);
        return $"{prefix}-{randomNumber}";
    }

}
