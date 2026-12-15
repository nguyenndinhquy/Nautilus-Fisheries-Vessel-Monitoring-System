using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Interfaces.Services;
using QuanLyTauCa.Application.Common.Models;
using QuanLyTauCa.Application.DTOs;
using System.Threading;
using System.Threading.Tasks;

namespace QuanLyTauCa.Application.Services
{
    public class AuthService : IAuthService
    {
        private readonly IApiClient _apiClient;
        private readonly ILoggingService _logger;
        private string? _token;

        public AuthService(IApiClient apiClient, ILoggingService logger)
        {
            _apiClient = apiClient;
            _logger = logger;
        }

        public async Task<RegisterResponse> RegisterAsync(RegisterUserDto registerDto, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Attempting to register user: {Username}", registerDto.Username);
            var response = await _apiClient.RegisterAsync<RegisterResponse>(registerDto, cancellationToken: cancellationToken);
            return response;
        }

        public async Task<bool> CheckUsernameExistsAsync(string username, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Checking if username exists: {Username}", username);
            return await _apiClient.CheckUsernameExistsAsync(username, cancellationToken);
        }

        public async Task<bool> CheckEmailExistsAsync(string email, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Checking if email exists: {Email}", email);
            return await _apiClient.CheckEmailExistsAsync(email, cancellationToken);
        }

        public async Task<GenericApiResponse> ChangePasswordAsync(string currentPassword, string newPassword, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Attempting to change password.");
            return await _apiClient.ChangePasswordAsync(currentPassword, newPassword, cancellationToken);
        }

        public async Task<UserProfileResponse> GetCurrentUserProfileAsync(CancellationToken cancellationToken)
        {
            _logger.LogInformation("Fetching current user profile.");
            return await _apiClient.GetCurrentUserProfileAsync(cancellationToken);
        }

        public async Task<UserProfileResponse> UpdateUserProfileAsync(UpdateUserProfileRequest request, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Updating user profile for user: {Email}", request.Email);
            return await _apiClient.UpdateUserProfileAsync(request, cancellationToken);
        }

        public async Task<LoginResponse> LoginAsync(LoginRequest request, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Attempting login for user: {Username}", request.Username);
            var response = await _apiClient.PostAsync<LoginResponse>(
                "api/auth/login",
                request,
                cancellationToken
            );
            return response;
        }

        public async Task<GenericApiResponse> ForgotPasswordAsync(string email, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Requesting password reset for email: {Email}", email);
            var response = await _apiClient.PostAsync<GenericApiResponse>(
                "api/auth/forgot-password", 
                new { email = email },
                cancellationToken
            );
            return response;
        }

        public void SetAccessToken(string? token)
        {
            _token = token;
            if (!string.IsNullOrEmpty(token))
            {
                _logger.LogInformation($"✅ AuthService: Token stored (length: {token.Length})");
            }
            else
            {
                _logger.LogWarning("⚠️ AuthService: Token is null or empty!");
            }
            // We don't set it on ApiClient anymore since ApiClient will pull it from here
            // _apiClient.SetAccessToken(token); 
        }

        public string? AccessToken => _token;
    }
}
