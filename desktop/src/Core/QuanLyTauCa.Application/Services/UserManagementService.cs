using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Interfaces.Services;
using QuanLyTauCa.Application.Common.Models;
using System.Threading;
using System.Threading.Tasks;

namespace QuanLyTauCa.Application.Services
{
    public class UserManagementService : IUserManagementService
    {
        private readonly IApiClient _apiClient;
        private readonly ILoggingService _logger;

        public UserManagementService(IApiClient apiClient, ILoggingService logger)
        {
            _apiClient = apiClient;
            _logger = logger;
        }

        public async Task<ManagedUserListResponse> GetManagedUsersAsync(AdminUserQueryParameters query, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Fetching managed users with query: {Query}", query);
            return await _apiClient.GetManagedUsersAsync(query, cancellationToken);
        }

        public async Task<ManagedUserResponse> CreateManagedUserAsync(CreateManagedUserRequest request, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Creating managed user: {Username}", request.Username);
            return await _apiClient.CreateManagedUserAsync(request, cancellationToken);
        }

        public async Task<ManagedUserResponse> UpdateManagedUserAsync(string userId, UpdateManagedUserRequest request, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Updating managed user: {UserId}", userId);
            return await _apiClient.UpdateManagedUserAsync(userId, request, cancellationToken);
        }

        public async Task<ManagedUserPasswordResponse> ResetManagedUserPasswordAsync(string userId, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Resetting password for managed user: {UserId}", userId);
            return await _apiClient.ResetManagedUserPasswordAsync(userId, cancellationToken);
        }

        public async Task<ManagedUserResponse> UpdateManagedUserStatusAsync(string userId, UpdateManagedUserStatusRequest request, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Updating status for managed user: {UserId} to {IsActive}", userId, request.IsActive);
            return await _apiClient.UpdateManagedUserStatusAsync(userId, request, cancellationToken);
        }

        public async Task DeleteManagedUserAsync(string userId, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Deleting managed user: {UserId}", userId);
            await _apiClient.DeleteManagedUserAsync(userId, cancellationToken);
        }
    }
}
