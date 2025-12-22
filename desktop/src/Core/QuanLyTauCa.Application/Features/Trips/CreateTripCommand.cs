using System;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Models;

namespace QuanLyTauCa.Application.Features.Trips;

/// <summary>
/// Command for creating a new trip
/// </summary>
public class CreateTripCommand
{
    public string VesselId { get; set; } = string.Empty;
    public DateTime DepartureDate { get; set; }
    public DateTime ExpectedReturnDate { get; set; }
    public string DeparturePort { get; set; } = string.Empty;
    public List<string> CrewIds { get; set; } = new();
}

public class CreateTripCommandHandler
{
    private readonly IApiClient _apiClient;

    public CreateTripCommandHandler(IApiClient apiClient)
    {
        _apiClient = apiClient;
    }

    public async Task<TripDetailApiResponse> Handle(CreateTripCommand command, CancellationToken cancellationToken = default)
    {
        var payload = new
        {
            vesselId = command.VesselId,
            departureTime = command.DepartureDate.ToString("yyyy-MM-ddTHH:mm:ss.fffZ"),
            expectedReturnTime = command.ExpectedReturnDate.ToString("yyyy-MM-ddTHH:mm:ss.fffZ"),
            departurePort = command.DeparturePort,
            crewIds = command.CrewIds
        };

        var response = await _apiClient.PostAsync<TripDetailApiResponse>(
            "api/trips/planning",
            payload,
            cancellationToken
        );

        return response;
    }
}
