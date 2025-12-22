using System.Threading;
using System.Threading.Tasks;
using QuanLyTauCa.Application.Common.Interfaces;

namespace QuanLyTauCa.Application.Features.Trips;

/// <summary>
/// Query for getting trip details by ID
/// </summary>
public class GetTripDetailQuery
{
    public string TripId { get; set; } = string.Empty;

    public GetTripDetailQuery(string tripId)
    {
        TripId = tripId;
    }
}

public class GetTripDetailQueryHandler
{
    private readonly IApiClient _apiClient;

    public GetTripDetailQueryHandler(IApiClient apiClient)
    {
        _apiClient = apiClient;
    }

    public async Task<TripDetailApiResponse> Handle(GetTripDetailQuery query, CancellationToken cancellationToken = default)
    {
        var response = await _apiClient.GetTripByIdAsync<TripDetailApiResponse>(query.TripId, cancellationToken);
        return response;
    }
}
