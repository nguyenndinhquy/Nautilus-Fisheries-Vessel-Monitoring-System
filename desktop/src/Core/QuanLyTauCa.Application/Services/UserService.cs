using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Interfaces.Services;
using QuanLyTauCa.Application.Common.Models;
using QuanLyTauCa.Application.DTOs;
using System;
using System.Collections.Generic;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;

namespace QuanLyTauCa.Application.Services
{
    public class UserService : IUserService
    {
        private readonly IApiClient _apiClient;
        private readonly ILoggingService _logger;

        public UserService(IApiClient apiClient, ILoggingService logger)
        {
            _apiClient = apiClient;
            _logger = logger;
        }

        public async Task<IEnumerable<UserDto>> GetFleetOwnersAsync(CancellationToken cancellationToken = default)
        {
            try
            {
                _logger.LogInformation("Fetching fleet owners from API");

                // Call backend: GET /users?role=fleet_owner
                var response = await _apiClient.GetAsync<ApiResponse<List<UserDto>>>(
                    "api/users?role=fleet_owner",
                    cancellationToken
                );

                // Check if response is successful
                if (response == null || !response.IsSuccess)
                {
                    _logger.LogWarning("API returned non-success status for GetFleetOwners");
                    return new List<UserDto>();
                }

                if (response.Data == null)
                {
                    _logger.LogWarning("API returned null data for GetFleetOwners");
                    return new List<UserDto>();
                }

                _logger.LogInformation("Successfully fetched {Count} fleet owners", response.Data.Count);
                return response.Data;
            }
            catch (HttpRequestException ex)
            {
                _logger.LogError(ex, "HTTP error while fetching fleet owners");
                throw new Exception($"Failed to fetch fleet owners: {ex.Message}", ex);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Unexpected error while fetching fleet owners");
                throw;
            }
        }
    }
}
