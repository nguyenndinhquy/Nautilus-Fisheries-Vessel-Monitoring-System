using System.Text.Json.Serialization;

namespace QuanLyTauCa.Application.Features.Vessels;

/// <summary>
/// API Response wrapper for vessel tracking data
/// </summary>
public class VesselTrackingApiResponse
{
    [JsonPropertyName("status")]
    public string Status { get; set; } = string.Empty;

    [JsonPropertyName("data")]
    public List<VesselPositionApiDto>?  Data { get; set; }
}

/// <summary>
/// DTO for vessel position from API (matches backend response format)
/// Contains WKT geometry string that needs to be parsed
/// </summary>
public class VesselPositionApiDto
{
    [JsonPropertyName("id")]
    public string Id { get; set; } = string.Empty;

    [JsonPropertyName("vesselId")]
    public string VesselId { get; set; } = string.Empty;

    [JsonPropertyName("tripId")]
    public string? TripId { get; set; }

    [JsonPropertyName("timestamp")]
    public DateTime Timestamp { get; set; }

    [JsonPropertyName("latitude")]
    public decimal Latitude { get; set; }

    [JsonPropertyName("longitude")]
    public decimal Longitude { get; set; }

    /// <summary>
    /// WKT geometry string (e.g., "POINT(105.12345 10.67890)")
    /// Needs to be parsed using NetTopologySuite.IO.WKTReader
    /// </summary>
    [JsonPropertyName("geom")]
    public string? Geom { get; set; }

    [JsonPropertyName("gpsAccuracyMeters")]
    public decimal? GpsAccuracyMeters { get; set; }

    [JsonPropertyName("speedKnots")]
    public decimal? SpeedKnots { get; set; }

    [JsonPropertyName("headingDegrees")]
    public int? HeadingDegrees { get; set; }

    [JsonPropertyName("signalQuality")]
    public int? SignalQuality { get; set; }

    [JsonPropertyName("deviceStatus")]
    public string DeviceStatus { get; set; } = "offline";

    // Vessel info (populated via JOIN in backend)
    [JsonPropertyName("vessel")]
    public VesselInfoDto? Vessel { get; set; }
}

/// <summary>
/// Vessel basic info from API
/// </summary>
public class VesselInfoDto
{
    [JsonPropertyName("id")]
    public string Id { get; set; } = string.Empty;

    [JsonPropertyName("vesselCode")]
    public string VesselCode { get; set; } = string.Empty;

    [JsonPropertyName("vesselName")]
    public string? VesselName { get; set; }

    [JsonPropertyName("vesselType")]
    public string? VesselType { get; set; }

    [JsonPropertyName("ownerId")]
    public string? OwnerId { get; set; }

    [JsonPropertyName("status")]
    public string Status { get; set; } = "active";
}
