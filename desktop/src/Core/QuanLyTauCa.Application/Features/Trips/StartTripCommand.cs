using System.Threading;
using System.Threading.Tasks;
using QuanLyTauCa.Application.Common.Interfaces;

namespace QuanLyTauCa.Application.Features.Trips;

/// <summary>
/// Command for starting a trip (Captain role only)
/// Changes trip status from 'approved' to 'in_progress'
/// </summary>
public class StartTripCommand
{
    public string TripId { get; set; }

    public StartTripCommand(string tripId)
    {
        TripId = tripId;
    }
}

public class StartTripCommandHandler
{
    private readonly IApiClient _apiClient;

    public StartTripCommandHandler(IApiClient apiClient)
    {
        _apiClient = apiClient;
    }

    public async Task<TripDetailApiResponse> Handle(StartTripCommand command, CancellationToken cancellationToken = default)
    {
        var response = await _apiClient.StartTripAsync<TripDetailApiResponse>(
            command.TripId,
            cancellationToken
        );
        
        return response;
    }
}
