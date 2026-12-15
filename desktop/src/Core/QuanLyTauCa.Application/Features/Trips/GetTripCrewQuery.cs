using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;
using QuanLyTauCa.Application.Common.Interfaces;

namespace QuanLyTauCa.Application.Features.Trips;

/// <summary>
/// Query for fetching crew members assigned to a trip
/// </summary>
public class GetTripCrewQuery
{
    public string TripId { get; set; }

    public GetTripCrewQuery(string tripId)
    {
        TripId = tripId;
    }
}

public class GetTripCrewQueryHandler
{
    private readonly IApiClient _apiClient;

    public GetTripCrewQueryHandler(IApiClient apiClient)
    {
        _apiClient = apiClient;
    }

    public async Task<TripCrewApiResponse> Handle(GetTripCrewQuery query, CancellationToken cancellationToken = default)
    {
        var response = await _apiClient.GetTripCrewAsync<TripCrewApiResponse>(
            query.TripId,
            cancellationToken
        );
        
        return response;
    }
}

/// <summary>
/// API Response for trip crew list
/// </summary>
public class TripCrewApiResponse
{
    public string Status { get; set; } = string.Empty;
    public List<CrewAssignmentDto> Data { get; set; } = new();
}

public class CrewAssignmentDto
{
    public string Id { get; set; } = string.Empty;
    public string TripId { get; set; } = string.Empty;
    public string CrewId { get; set; } = string.Empty;
    public string? Role { get; set; }
    public System.DateTime JoinDate { get; set; }
    public System.DateTime? LeaveDate { get; set; }
    public CrewDto Crew { get; set; } = new();
}

public class CrewDto
{
    public string Id { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string? CitizenId { get; set; }
    public string? Phone { get; set; }
    public string? RoleOnVessel { get; set; }
    public string? CertificationNumber { get; set; }
}
