using System;
using System.Collections.Generic;
using System.Text.Json.Serialization;

namespace QuanLyTauCa.Application.Features.Trips;

/// <summary>
/// API response for fishing logs endpoint
/// GET /api/trips/fishing-logs/trip/:tripId
/// </summary>
public class FishingLogsApiResponse
{
    [JsonPropertyName("status")]
    public string Status { get; set; } = string.Empty;

    [JsonPropertyName("data")]
    public List<FishingLogApiDto> Data { get; set; } = new();
}

public class FishingLogApiDto
{
    [JsonPropertyName("id")]
    public string Id { get; set; } = string.Empty;

    [JsonPropertyName("tripId")]
    public string TripId { get; set; } = string.Empty;

    [JsonPropertyName("catchTime")]
    public DateTime CatchTime { get; set; }

    [JsonPropertyName("geom")]
    public string? Geom { get; set; } // WKT format: "POINT(lon lat)"

    [JsonPropertyName("species")]
    public List<SpeciesCatch> Species { get; set; } = new();

    [JsonPropertyName("totalWeight")]
    public decimal TotalWeight { get; set; }

    [JsonPropertyName("gearType")]
    public string? GearType { get; set; }

    [JsonPropertyName("photoUrl")]
    public string? PhotoUrl { get; set; }

    [JsonPropertyName("notes")]
    public string? Notes { get; set; }

    [JsonPropertyName("createdAt")]
    public DateTime CreatedAt { get; set; }
}

public class SpeciesCatch
{
    [JsonPropertyName("id")]
    public string Id { get; set; } = string.Empty;

    [JsonPropertyName("speciesName")]
    public string SpeciesName { get; set; } = string.Empty; // Cá ngừ, Mực, v.v.

    [JsonPropertyName("speciesCode")]
    public string? SpeciesCode { get; set; } // FAO species code

    [JsonPropertyName("weightKg")]
    public decimal WeightKg { get; set; }

    [JsonPropertyName("count")]
    public int? Count { get; set; }
}

/// <summary>
/// Generic API response for operations (approve, reject, etc.)
/// </summary>
public class GenericApiResponse
{
    [JsonPropertyName("status")]
    public string Status { get; set; } = string.Empty;

    [JsonPropertyName("message")]
    public string? Message { get; set; }

    [JsonPropertyName("data")]
    public object? Data { get; set; }
}
