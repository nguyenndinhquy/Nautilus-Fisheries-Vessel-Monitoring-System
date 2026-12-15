using QuanLyTauCa.Application.Common.Models;
using QuanLyTauCa.Application.DTOs;
using System.Threading;
using System.Threading.Tasks;

namespace QuanLyTauCa.Application.Common.Interfaces.Services
{
    public interface IAuthService
    {
        Task<RegisterResponse> RegisterAsync(RegisterUserDto registerDto, CancellationToken cancellationToken);
        Task<bool> CheckUsernameExistsAsync(string username, CancellationToken cancellationToken);
        Task<bool> CheckEmailExistsAsync(string email, CancellationToken cancellationToken);
        Task<GenericApiResponse> ChangePasswordAsync(string currentPassword, string newPassword, CancellationToken cancellationToken);
        Task<UserProfileResponse> GetCurrentUserProfileAsync(CancellationToken cancellationToken);
        Task<UserProfileResponse> UpdateUserProfileAsync(UpdateUserProfileRequest request, CancellationToken cancellationToken);
        Task<LoginResponse> LoginAsync(LoginRequest request, CancellationToken cancellationToken);
        Task<GenericApiResponse> ForgotPasswordAsync(string email, CancellationToken cancellationToken);
        void SetAccessToken(string? token);
        string? AccessToken { get; }
        // Add other auth related methods like Login, Logout, ForgotPassword, ResetPassword etc.
    }
}
