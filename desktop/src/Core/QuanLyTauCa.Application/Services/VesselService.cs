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
    public class VesselService : IVesselService
    {
        private readonly IApiClient _apiClient;
        private readonly ILoggingService _logger;

        public VesselService(IApiClient apiClient, ILoggingService logger)
        {
            _apiClient = apiClient;
            _logger = logger;
        }

        public async Task<PaginatedResult<VesselDto>> GetVesselsAsync(int page, int pageSize, string sortBy, string sortOrder, string? searchTerm, CancellationToken cancellationToken)
        {
            // Convert page-based pagination to offset-based for backend API
            var offset = (page - 1) * pageSize;
            
            _logger.LogInformation("Fetching vessels with page={Page}, pageSize={PageSize}, sortBy={SortBy}, sortOrder={SortOrder}, search={Search} (converted to offset={Offset})",
                page, pageSize, sortBy, sortOrder, searchTerm, offset);

            var queryParams = new
            {
                limit = pageSize,
                offset = offset,
                sortBy = sortBy,
                sortOrder = sortOrder,
                search = searchTerm
            };

            var response = await _apiClient.GetVesselsAsync<ApiResponse<List<VesselDto>>>(queryParams, cancellationToken);

            if (response == null || response.Data == null)
            {
                _logger.LogWarning("API response for GetVesselsAsync was null or contained no data.");
                return new PaginatedResult<VesselDto>
                {
                    Data = new List<VesselDto>(),
                    Pagination = new PaginationInfo()
                };
            }

            // Backend returns: { data: [], pagination: { total, limit, offset } }
            // Convert to PaginationInfo structure expected by ViewModels
            var backendPagination = response.Pagination;
            var totalItems = backendPagination?.Total ?? 0;
            var currentLimit = backendPagination?.Limit ?? pageSize;
            var currentOffset = backendPagination?.Offset ?? 0;
            
            var totalPages = currentLimit > 0 ? (int)Math.Ceiling((double)totalItems / currentLimit) : 0;
            var currentPage = currentLimit > 0 ? (currentOffset / currentLimit) + 1 : 1;

            return new PaginatedResult<VesselDto>
            {
                Data = response.Data,
                Pagination = new PaginationInfo
                {
                    Page = currentPage,
                    Limit = currentLimit,
                    TotalCount = totalItems,
                    TotalPages = totalPages,
                    HasNext = currentPage < totalPages,
                    HasPrevious = currentPage > 1
                }
            };
        }

        public async Task<VesselDto> GetVesselByIdAsync(string vesselId, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Fetching vessel details for ID: {VesselId}", vesselId);

            try
            {
                var response = await _apiClient.GetVesselByIdAsync<ApiResponse<VesselDto>>(vesselId, cancellationToken);

                if (response == null || !response.IsSuccess || response.Data == null)
                {
                    _logger.LogWarning("API returned non-success or null data for vessel {VesselId}", vesselId);
                    throw new Exception($"Vessel with ID {vesselId} not found");
                }

                _logger.LogInformation("Successfully fetched vessel {VesselId}", vesselId);
                return response.Data;
            }
            catch (HttpRequestException ex)
            {
                _logger.LogError(ex, "HTTP error while fetching vessel {VesselId}", vesselId);
                throw new Exception($"Failed to fetch vessel: {ex.Message}", ex);
            }
        }

        public async Task<VesselDto> CreateVesselAsync(CreateVesselRequest request, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Creating new vessel: {VesselCode}", request.VesselCode);

            try
            {
                var response = await _apiClient.PostAsync<ApiResponse<VesselDto>>(
                    "api/vessels",
                    request,
                    cancellationToken
                );

                if (response == null || !response.IsSuccess || response.Data == null)
                {
                    _logger.LogWarning("API returned non-success or null data when creating vessel");
                    throw new Exception("Failed to create vessel: API returned invalid response");
                }

                _logger.LogInformation("Successfully created vessel {VesselCode} with ID {VesselId}",
                    request.VesselCode, response.Data.Id);
                return response.Data;
            }
            catch (HttpRequestException ex)
            {
                _logger.LogError(ex, "HTTP error while creating vessel {VesselCode}", request.VesselCode);
                throw new Exception($"Failed to create vessel: {ex.Message}", ex);
            }
        }

        public async Task<VesselDto> UpdateVesselAsync(string vesselId, UpdateVesselRequest request, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Updating vessel: {VesselId}", vesselId);

            try
            {
                var response = await _apiClient.PutAsync<ApiResponse<VesselDto>>(
                    $"api/vessels/{vesselId}",
                    request,
                    cancellationToken
                );

                if (response == null || !response.IsSuccess || response.Data == null)
                {
                    _logger.LogWarning("API returned non-success or null data when updating vessel {VesselId}", vesselId);
                    throw new Exception($"Failed to update vessel {vesselId}: API returned invalid response");
                }

                _logger.LogInformation("Successfully updated vessel {VesselId}", vesselId);
                return response.Data;
            }
            catch (HttpRequestException ex)
            {
                _logger.LogError(ex, "HTTP error while updating vessel {VesselId}", vesselId);
                throw new Exception($"Failed to update vessel: {ex.Message}", ex);
            }
        }

        public async Task<bool> DeleteVesselAsync(string vesselId, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Deleting vessel with ID: {VesselId}", vesselId);
            try
            {
                await _apiClient.DeleteAsync($"api/vessels/{vesselId}", cancellationToken);
                _logger.LogInformation("Vessel {VesselId} deleted successfully.", vesselId);
                return true;
            }
            catch (HttpRequestException ex)
            {
                _logger.LogError(ex, "Failed to delete vessel {VesselId}: {Message}", vesselId, ex.Message);
                return false;
            }
        }
    }
}
