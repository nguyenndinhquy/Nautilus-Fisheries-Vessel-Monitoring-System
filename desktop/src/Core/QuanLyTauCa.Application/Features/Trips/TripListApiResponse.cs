using System;
using System.Collections.Generic;
using System.Text.Json.Serialization;

namespace QuanLyTauCa.Application.Features.Trips;

/// <summary>
/// API response for trip list endpoint
/// GET /api/trips/planning
/// Backend returns: {"status": "success", "data": [{trip1}, {trip2}, ...]}
/// </summary>
public class TripListApiResponse
{
    [JsonPropertyName("status")]
    public string Status { get; set; } = string.Empty;

    [JsonPropertyName("data")]
    public List<TripApiDto> Data { get; set; } = new();
}

/// <summary>
/// Trip DTO matching backend JSON structure
/// </summary>
public class TripApiDto
{
    [JsonPropertyName("id")]
    public string Id { get; set; } = string.Empty;

    [JsonPropertyName("tripCode")]
    public string TripCode { get; set; } = string.Empty;

    [JsonPropertyName("vesselId")]
    public string VesselId { get; set; } = string.Empty;

    [JsonPropertyName("vessel")]
    public VesselInfo? Vessel { get; set; }

    [JsonPropertyName("tripStatus")]
    public string Status { get; set; } = string.Empty; // "planning", "in_progress", "completed"

    [JsonPropertyName("approvalStatus")]
    public string? ApprovalStatus { get; set; } // "pending", "approved", "rejected"

    [JsonPropertyName("departureTime")]
    public DateTime DepartureDate { get; set; }

    [JsonPropertyName("expectedReturnTime")]
    public DateTime ExpectedReturnDate { get; set; }

    [JsonPropertyName("actualReturnTime")]
    public DateTime? ReturnDate { get; set; }

    [JsonPropertyName("departurePort")]
    public string DeparturePort { get; set; } = string.Empty;

    [JsonPropertyName("arrivalPort")]
    public string? ArrivalPort { get; set; }

    [JsonPropertyName("crewCount")]
    public int? CrewCount { get; set; }

    [JsonPropertyName("totalCatch")]
    public decimal? TotalCatch { get; set; }

    [JsonPropertyName("captainName")]
    public string? CaptainName { get; set; }

    [JsonPropertyName("createdAt")]
    public DateTime CreatedAt { get; set; }

    [JsonPropertyName("updatedAt")]
    public DateTime UpdatedAt { get; set; }
}

public class VesselInfo
{
    [JsonPropertyName("id")]
    public string Id { get; set; } = string.Empty;

    [JsonPropertyName("vesselCode")]
    public string VesselCode { get; set; } = string.Empty;

    [JsonPropertyName("vesselName")]
    public string Name { get; set; } = string.Empty;

    [JsonPropertyName("registrationNumber")]
    public string RegistrationNumber { get; set; } = string.Empty;
}
