using System.Threading;
using System.Threading.Tasks;
using QuanLyTauCa.Application.Common.Interfaces;

namespace QuanLyTauCa.Application.Features.Trips;

/// <summary>
/// Query for getting list of trips
/// </summary>
public class GetTripsQuery
{
    public int Page { get; set; } = 1;
    public int Limit { get; set; } = 20;
    public string? Status { get; set; } // "planning", "approved", "on_sea", "completed"
    public string? ApprovalStatus { get; set; } // "pending", "approved", "rejected"
}

/// <summary>
/// Handler for GetTripsQuery with OFFSET pagination
/// </summary>
public class GetTripsQueryHandler
{
    private readonly IApiClient _apiClient;

    public GetTripsQueryHandler(IApiClient apiClient)
    {
        _apiClient = apiClient;
    }

    public async Task<TripListApiResponse> Handle(GetTripsQuery query, CancellationToken cancellationToken = default)
    {
        // ✅ CRITICAL: Calculate Offset from Page and Limit
        var offset = (query.Page - 1) * query.Limit;
        
        var queryParams = new
        {
            tripStatus = query.Status,
            approvalStatus = query.ApprovalStatus,
            limit = query.Limit,
            offset = offset // Use offset instead of page
        };

        // Call API and return response
        var response = await _apiClient.GetTripsAsync<TripListApiResponse>(queryParams, cancellationToken);
        
        return response;
    }
}
