using System;
using System.Collections.Generic;
using System.Text.Json.Serialization;

namespace QuanLyTauCa.Desktop.UI.Models
{
    /// <summary>
    /// Model representing a fishing vessel
    /// </summary>
    public class VesselModel
    {
        [JsonPropertyName("id")]
        public string Id { get; set; } = string.Empty;
        
        [JsonIgnore]
        public int DisplayIndex { get; set; }

        [JsonPropertyName("registrationNumber")]
        public string RegistrationNumber { get; set; } = string.Empty;
        
        [JsonPropertyName("name")]
        public string Name { get; set; } = string.Empty;
        
        [JsonPropertyName("vesselType")]
        public string VesselType { get; set; } = string.Empty;
        
        // Dimensions
        [JsonPropertyName("length")]
        public decimal? Length { get; set; }
        
        [JsonPropertyName("width")]
        public decimal? Width { get; set; }
        
        [JsonPropertyName("depth")]
        public decimal? Depth { get; set; }
        
        [JsonPropertyName("grossTonnage")]
        public decimal? GrossTonnage { get; set; }
        
        // Engine
        [JsonPropertyName("enginePower")]
        public int? EnginePower { get; set; }
        
        [JsonPropertyName("engineModel")]
        public string? EngineModel { get; set; }
        
        // Status
        [JsonPropertyName("status")]
        public string Status { get; set; } = "ACTIVE";
        
        [JsonPropertyName("homePort")]
        public string HomePort { get; set; } = string.Empty;
        
        [JsonPropertyName("currentLocation")]
        public string? CurrentLocation { get; set; }
        
        // People
        [JsonPropertyName("captainName")]
        public string? CaptainName { get; set; }
        
        [JsonPropertyName("ownerName")]
        public string? OwnerName { get; set; }
        
        [JsonPropertyName("ownerPhone")]
        public string? OwnerPhone { get; set; }
        
        [JsonPropertyName("ownerId")]
        public string? OwnerId { get; set; }
        
        // VMS & Location Data
        [JsonPropertyName("vmsStatus")]
        public string? VmsStatus { get; set; }
        
        [JsonPropertyName("vmsDeviceId")]
        public string? VmsDeviceId { get; set; }
        
        [JsonPropertyName("lastLocationUpdate")]
        public DateTime? LastLocationUpdate { get; set; }
        
        // Certificate Data
        [JsonPropertyName("certificateCount")]
        public int? CertificateCount { get; set; }
        
        [JsonPropertyName("imoNumber")]
        public string? ImoNumber { get; set; }
        
        // Build Info
        [JsonPropertyName("buildYear")]
        public int? BuildYear { get; set; }
        
        [JsonPropertyName("manufacturer")]
        public string? Manufacturer { get; set; }
        
        // Dates
        [JsonPropertyName("registrationDate")]
        public DateTime? RegistrationDate { get; set; }
        
        [JsonPropertyName("lastInspectionDate")]
        public DateTime? LastInspectionDate { get; set; }
        
        [JsonPropertyName("nextInspectionDate")]
        public DateTime? NextInspectionDate { get; set; }
        
        [JsonPropertyName("createdAt")]
        public DateTime CreatedAt { get; set; }
        
        [JsonPropertyName("updatedAt")]
        public DateTime UpdatedAt { get; set; }
    }

    /// <summary>
    /// Response wrapper for vessel list API
    /// </summary>
    public class VesselListResponse
    {
        [JsonPropertyName("vessels")]
        public List<VesselModel> Vessels { get; set; } = new();
        
        [JsonPropertyName("pagination")]
        public PaginationInfo Pagination { get; set; } = new();
    }

    /// <summary>
    /// Pagination metadata
    /// </summary>
    public class PaginationInfo
    {
        [JsonPropertyName("currentPage")]
        public int CurrentPage { get; set; }
        
        [JsonPropertyName("totalPages")]
        public int TotalPages { get; set; }
        
        [JsonPropertyName("totalItems")]
        public int TotalItems { get; set; }
        
        [JsonPropertyName("itemsPerPage")]
        public int ItemsPerPage { get; set; }
        
        [JsonPropertyName("hasNextPage")]
        public bool HasNextPage { get; set; }
        
        [JsonPropertyName("hasPreviousPage")]
        public bool HasPreviousPage { get; set; }
    }

    /// <summary>
    /// API response wrapper
    /// </summary>
    public class VesselApiResponse
    {
        [JsonPropertyName("success")]
        public bool Success { get; set; }
        
        [JsonPropertyName("data")]
        public VesselListData? Data { get; set; }
        
        [JsonPropertyName("message")]
        public string? Message { get; set; }
    }

    /// <summary>
    /// Data structure from API
    /// </summary>
    public class VesselListData
    {
        [JsonPropertyName("vessels")]
        public List<VesselModel> Vessels { get; set; } = new();
        
        [JsonPropertyName("pagination")]
        public PaginationInfo Pagination { get; set; } = new();
    }
}
