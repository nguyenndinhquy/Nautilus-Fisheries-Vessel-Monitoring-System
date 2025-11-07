using MediatR;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Features.Vessels;

namespace QuanLyTauCa.Application.Features.Statistics;

/// <summary>
/// Handler xử lý GetVesselStatisticsQuery
/// Gọi API backend để lấy thống kê tàu cá
/// </summary>
public class GetVesselStatisticsQueryHandler : IRequestHandler<GetVesselStatisticsQuery, VesselStatisticsDto>
{
    private readonly IApiClient _apiClient;
    private readonly ILoggingService _logger;

    public GetVesselStatisticsQueryHandler(IApiClient apiClient, ILoggingService logger)
    {
        _apiClient = apiClient;
        _logger = logger;
    }

    public async Task<VesselStatisticsDto> Handle(GetVesselStatisticsQuery request, CancellationToken cancellationToken)
    {
        try
        {
            _logger.LogInformation("Fetching vessel statistics from API");

            // Gọi API backend
            var response = await _apiClient.GetAsync<ApiResponse<VesselStatisticsDto>>(
                "api/vessels/statistics",
                cancellationToken
            );

            if (!response.Success || response.Data == null)
            {
                _logger.LogWarning("API returned unsuccessful response or null data for statistics");
                return new VesselStatisticsDto();
            }

            _logger.LogInformation("Successfully fetched vessel statistics");
            return response.Data;
        }
        catch (HttpRequestException ex)
        {
            _logger.LogError(ex, "HTTP request failed while fetching vessel statistics");
            // Trả về statistics rỗng thay vì throw để UI không bị crash
            return new VesselStatisticsDto();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Unexpected error while fetching vessel statistics");
            return new VesselStatisticsDto();
        }
    }
}

/// <summary>
/// Generic API Response wrapper
/// </summary>
public class ApiResponse<T>
{
    public bool Success { get; set; }
    public T? Data { get; set; }
    public string? Message { get; set; }
}
