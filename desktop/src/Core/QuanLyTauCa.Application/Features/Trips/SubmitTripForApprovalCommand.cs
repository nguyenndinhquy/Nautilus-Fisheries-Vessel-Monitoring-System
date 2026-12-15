using System.Threading;
using System.Threading.Tasks;
using QuanLyTauCa.Application.Common.Interfaces;

namespace QuanLyTauCa.Application.Features.Trips;

/// <summary>
/// Command for submitting a trip for approval (Captain role only)
/// </summary>
public class SubmitTripForApprovalCommand
{
    public string TripId { get; set; }

    public SubmitTripForApprovalCommand(string tripId)
    {
        TripId = tripId;
    }
}

public class SubmitTripForApprovalCommandHandler
{
    private readonly IApiClient _apiClient;

    public SubmitTripForApprovalCommandHandler(IApiClient apiClient)
    {
        _apiClient = apiClient;
    }

    public async Task<TripDetailApiResponse> Handle(SubmitTripForApprovalCommand command, CancellationToken cancellationToken = default)
    {
        var response = await _apiClient.SubmitTripForApprovalAsync<TripDetailApiResponse>(
            command.TripId,
            cancellationToken
        );
        
        return response;
    }
}
