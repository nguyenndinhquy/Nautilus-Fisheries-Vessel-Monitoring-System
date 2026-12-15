using System.Threading;
using System.Threading.Tasks;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Models;

namespace QuanLyTauCa.Application.Features.Trips;

/// <summary>
/// Command for approving a trip (Government role only)
/// </summary>
public class ApproveTripCommand
{
    public string TripId { get; set; }
    public string Notes { get; set; }

    public ApproveTripCommand(string tripId, string notes)
    {
        TripId = tripId;
        Notes = notes;
    }
}

public class ApproveTripCommandHandler
{
    private readonly IApiClient _apiClient;

    public ApproveTripCommandHandler(IApiClient apiClient)
    {
        _apiClient = apiClient;
    }

    public async Task<bool> Handle(ApproveTripCommand command, CancellationToken cancellationToken = default)
    {
        // ✅ CRITICAL: Use 'approvalNotes' field name to match backend API
        var payload = new { approvalNotes = command.Notes };
        
        await _apiClient.ApproveTripAsync<GenericApiResponse>(
            command.TripId,
            payload,
            cancellationToken
        );
        
        return true;
    }
}
