using System.Threading;
using System.Threading.Tasks;
using QuanLyTauCa.Application.Common.Interfaces;

namespace QuanLyTauCa.Application.Features.Trips;

/// <summary>
/// Command for completing a trip (Captain role only)
/// Changes trip status from 'in_progress' or 'returning' to 'completed'
/// Sets actualReturnTime to current timestamp
/// </summary>
public class CompleteTripCommand
{
    public string TripId { get; set; }

    public CompleteTripCommand(string tripId)
    {
        TripId = tripId;
    }
}

public class CompleteTripCommandHandler
{
    private readonly IApiClient _apiClient;

    public CompleteTripCommandHandler(IApiClient apiClient)
    {
        _apiClient = apiClient;
    }

    public async Task<TripDetailApiResponse> Handle(CompleteTripCommand command, CancellationToken cancellationToken = default)
    {
        var response = await _apiClient.CompleteTripAsync<TripDetailApiResponse>(
            command.TripId,
            cancellationToken
        );
        
        return response;
    }
}
