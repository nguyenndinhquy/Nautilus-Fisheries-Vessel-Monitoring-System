using System.Threading;
using System.Threading.Tasks;
using QuanLyTauCa.Application.Common.Interfaces;

namespace QuanLyTauCa.Application.Features.Trips;

/// <summary>
/// Query for getting fishing logs of a trip
/// </summary>
public class GetTripFishingLogsQuery
{
    public string TripId { get; set; } = string.Empty;

    public GetTripFishingLogsQuery(string tripId)
    {
        TripId = tripId;
    }
}

public class GetTripFishingLogsQueryHandler
{
    private readonly IApiClient _apiClient;

    public GetTripFishingLogsQueryHandler(IApiClient apiClient)
    {
        _apiClient = apiClient;
    }

    public async Task<FishingLogsApiResponse> Handle(GetTripFishingLogsQuery query, CancellationToken cancellationToken = default)
    {
        var response = await _apiClient.GetTripFishingLogsAsync<FishingLogsApiResponse>(query.TripId, cancellationToken);
        return response;
    }
}
