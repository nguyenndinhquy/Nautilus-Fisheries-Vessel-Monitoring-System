using System.Threading;
using System.Threading.Tasks;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Models;

namespace QuanLyTauCa.Application.Features.Trips;

/// <summary>
/// Command for rejecting a trip (Government role only)
/// </summary>
public class RejectTripCommand
{
    public string TripId { get; set; }
    public string Notes { get; set; }

    public RejectTripCommand(string tripId, string notes)
    {
        TripId = tripId;
        Notes = notes;
    }
}

public class RejectTripCommandHandler
{
    private readonly IApiClient _apiClient;

    public RejectTripCommandHandler(IApiClient apiClient)
    {
        _apiClient = apiClient;
    }

    public async Task<bool> Handle(RejectTripCommand command, CancellationToken cancellationToken = default)
    {
        // ✅ Use 'approvalNotes' field for consistency with approve
        var payload = new { approvalNotes = command.Notes };
        
        await _apiClient.RejectTripAsync<GenericApiResponse>(
            command.TripId,
            payload,
            cancellationToken
        );
        
        return true;
    }
}
