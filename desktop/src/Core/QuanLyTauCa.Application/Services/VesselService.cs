using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Interfaces.Services;
using QuanLyTauCa.Application.Common.Models;
using QuanLyTauCa.Application.DTOs;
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

        public async Task<PaginatedResult<VesselDto>> GetVesselsAsync(int page, int pageSize, string sortBy, string sortOrder, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Fetching vessels with page={Page}, pageSize={PageSize}, sortBy={SortBy}, sortOrder={SortOrder}",
                page, pageSize, sortBy, sortOrder);

            var queryParams = new
            {
                page = page,
                limit = pageSize,
                sortBy = sortBy,
                sortOrder = sortOrder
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

            return new PaginatedResult<VesselDto>
            {
                Data = response.Data,
                Pagination = new PaginationInfo
                {
                    Page = response.Pagination?.CurrentPage ?? 0,
                    Limit = response.Pagination?.PageSize ?? 0,
                    TotalCount = response.Pagination?.TotalItems ?? 0,
                    TotalPages = response.Pagination?.TotalPages ?? 0,
                    HasNext = (response.Pagination?.CurrentPage ?? 0) < (response.Pagination?.TotalPages ?? 0),
                    HasPrevious = (response.Pagination?.CurrentPage ?? 0) > 1
                }
            };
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
