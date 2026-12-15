using System.Threading;
using System.Threading.Tasks;
using QuanLyTauCa.Desktop.UI.Common.Services.Models;

namespace QuanLyTauCa.Desktop.UI.Common.Services;

public interface IUserRegistrationWorkflow
{
    Task<UserRegistrationValidationResult> ValidateAsync(
        UserRegistrationForm form,
        bool includeUniquenessChecks = true,
        string? existingUserId = null,
        CancellationToken cancellationToken = default);

    Task<string> GenerateUsernameAsync(
        string? prefix = null,
        CancellationToken cancellationToken = default);
}
