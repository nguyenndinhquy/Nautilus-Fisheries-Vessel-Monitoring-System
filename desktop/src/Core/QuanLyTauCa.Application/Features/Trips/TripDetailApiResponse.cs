using System;
using System.Collections.Generic;
using System.Text.Json.Serialization;

namespace QuanLyTauCa.Application.Features.Trips;

/// <summary>
/// API response for trip detail endpoint
/// GET /api/trips/planning/:id
/// </summary>
public class TripDetailApiResponse
{
    [JsonPropertyName("status")]
    public string Status { get; set; } = string.Empty;

    [JsonPropertyName("data")]
    public TripDetailApiDto Data { get; set; } = new();
}

public class TripDetailApiDto
{
    [JsonPropertyName("id")]
    public string Id { get; set; } = string.Empty;

    [JsonPropertyName("tripCode")]
    public string TripCode { get; set; } = string.Empty;

    [JsonPropertyName("vessel")]
    public VesselDetailInfo Vessel { get; set; } = new();

    [JsonPropertyName("tripStatus")]
    public string Status { get; set; } = string.Empty;

    [JsonPropertyName("approvalStatus")]
    public string? ApprovalStatus { get; set; }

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

    [JsonPropertyName("crew")]
    public List<CrewMember> Crew { get; set; } = new();

    [JsonPropertyName("documents")]
    public List<TripDocument> Documents { get; set; } = new();

    [JsonPropertyName("approvalNotes")]
    public string? ApprovalNotes { get; set; }

    [JsonPropertyName("approvedBy")]
    public string? ApprovedBy { get; set; }

    [JsonPropertyName("approvedAt")]
    public DateTime? ApprovedAt { get; set; }

    [JsonPropertyName("totalCatch")]
    public decimal? TotalCatch { get; set; }

    [JsonPropertyName("createdAt")]
    public DateTime CreatedAt { get; set; }

    [JsonPropertyName("updatedAt")]
    public DateTime UpdatedAt { get; set; }
}

public class VesselDetailInfo
{
    [JsonPropertyName("id")]
    public string Id { get; set; } = string.Empty;

    [JsonPropertyName("vesselCode")]
    public string VesselCode { get; set; } = string.Empty;

    [JsonPropertyName("vesselName")]
    public string Name { get; set; } = string.Empty;

    [JsonPropertyName("registrationNumber")]
    public string RegistrationNumber { get; set; } = string.Empty;

    [JsonPropertyName("ownerName")]
    public string? OwnerName { get; set; }
}

public class CrewMember
{
    [JsonPropertyName("id")]
    public string Id { get; set; } = string.Empty;

    [JsonPropertyName("fullName")]
    public string FullName { get; set; } = string.Empty;

    [JsonPropertyName("role")]
    public string Role { get; set; } = string.Empty; // "captain", "crew"

    [JsonPropertyName("citizenId")]
    public string? CitizenId { get; set; }

    [JsonPropertyName("phone")]
    public string? Phone { get; set; }
}

public class TripDocument
{
    [JsonPropertyName("id")]
    public string Id { get; set; } = string.Empty;

    [JsonPropertyName("documentType")]
    public string DocumentType { get; set; } = string.Empty; // "fishing_license", "safety_cert", etc.

    [JsonPropertyName("fileUrl")]
    public string FileUrl { get; set; } = string.Empty;

    [JsonPropertyName("uploadedAt")]
    public DateTime UploadedAt { get; set; }

    [JsonPropertyName("expiryDate")]
    public DateTime? ExpiryDate { get; set; }
}
