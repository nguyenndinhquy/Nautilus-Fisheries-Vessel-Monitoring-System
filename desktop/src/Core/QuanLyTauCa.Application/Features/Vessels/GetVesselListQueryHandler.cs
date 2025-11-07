using MediatR;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Models;

namespace QuanLyTauCa.Application.Features.Vessels;

/// <summary>
/// Handler xử lý GetVesselListQuery
/// Gọi API backend để lấy danh sách tàu cá với pagination
/// </summary>
public class GetVesselListQueryHandler : IRequestHandler<GetVesselListQuery, PaginatedResult<VesselDto>>
{
    private readonly IApiClient _apiClient;
    private readonly ILoggingService _logger;

    public GetVesselListQueryHandler(IApiClient apiClient, ILoggingService logger)
    {
        _apiClient = apiClient;
        _logger = logger;
    }

    public async Task<PaginatedResult<VesselDto>> Handle(GetVesselListQuery request, CancellationToken cancellationToken)
    {
        try
        {
            _logger.LogInformation("Fetching vessel list from API (Page: {Page}, Size: {Size})", request.Page, request.PageSize);

            // Build query string
            var queryParams = $"?page={request.Page}&limit={request.PageSize}&sortBy={request.SortBy}&sortOrder={request.SortOrder}";

            // Gọi API backend
            var response = await _apiClient.GetAsync<ApiResponseWithPagination<List<VesselDto>>>(
                $"api/vessels{queryParams}",
                cancellationToken
            );

            if (!response.Success || response.Data == null)
            {
                _logger.LogWarning("API returned unsuccessful response or null data");
                return new PaginatedResult<VesselDto>
                {
                    Data = new List<VesselDto>(),
                    Pagination = null
                };
            }

            _logger.LogInformation("Successfully fetched {Count} vessels", response.Data.Count);

            return new PaginatedResult<VesselDto>
            {
                Data = response.Data,
                Pagination = response.Pagination
            };
        }
        catch (HttpRequestException ex)
        {
            _logger.LogError(ex, "HTTP request failed while fetching vessel list");
            throw;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Unexpected error while fetching vessel list");
            throw;
        }
    }
}

/// <summary>
/// Generic API Response wrapper
/// Đồng bộ với cấu trúc response của backend Node.js
/// </summary>
public class ApiResponse<T>
{
    public bool Success { get; set; }
    public T? Data { get; set; }
    public string? Message { get; set; }
    public ApiError? Error { get; set; }
}

/// <summary>
/// API Response with pagination
/// </summary>
public class ApiResponseWithPagination<T> : ApiResponse<T>
{
    public PaginationInfo? Pagination { get; set; }
}

/// <summary>
/// API Error structure
/// </summary>
public class ApiError
{
    public string? Code { get; set; }
    public string? Message { get; set; }
}

