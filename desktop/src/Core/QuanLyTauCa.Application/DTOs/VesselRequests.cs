using System.Text.Json.Serialization;
using QuanLyTauCa.Domain.Enums;

namespace QuanLyTauCa.Application.DTOs
{
    /// <summary>
    /// Request DTO for creating a new vessel
    /// Maps to POST /vessels payload
    /// </summary>
    public class CreateVesselRequest
    {
        [JsonPropertyName("vesselCode")]
        public required string VesselCode { get; set; }

        [JsonPropertyName("vesselName")]
        public string? VesselName { get; set; }

        [JsonPropertyName("ownerId")]
        public required string OwnerId { get; set; }

        [JsonPropertyName("vesselType")]
        public string? VesselType { get; set; }

        [JsonPropertyName("lengthMeters")]
        public decimal? LengthMeters { get; set; }

        [JsonPropertyName("grossTonnage")]
        public decimal? GrossTonnage { get; set; }

        [JsonPropertyName("enginePowerHp")]
        public int? EnginePowerHp { get; set; }

        [JsonPropertyName("buildYear")]
        public int? BuildYear { get; set; }

        [JsonPropertyName("registrationPort")]
        public string? RegistrationPort { get; set; }

        [JsonPropertyName("imoNumber")]
        public string? ImoNumber { get; set; }

        [JsonPropertyName("vmsDeviceId")]
        public string? VmsDeviceId { get; set; }

        [JsonPropertyName("status")]
        public string Status { get; set; } = "active";
    }

    /// <summary>
    /// Request DTO for updating an existing vessel
    /// Maps to PUT /vessels/{id} payload
    /// All fields optional except those that cannot be changed
    /// </summary>
    public class UpdateVesselRequest
    {
        // vesselCode cannot be changed, so it's not included

        [JsonPropertyName("vesselName")]
        public string? VesselName { get; set; }

        [JsonPropertyName("ownerId")]
        public string? OwnerId { get; set; }

        [JsonPropertyName("vesselType")]
        public string? VesselType { get; set; }

        [JsonPropertyName("lengthMeters")]
        public decimal? LengthMeters { get; set; }

        [JsonPropertyName("grossTonnage")]
        public decimal? GrossTonnage { get; set; }

        [JsonPropertyName("enginePowerHp")]
        public int? EnginePowerHp { get; set; }

        [JsonPropertyName("buildYear")]
        public int? BuildYear { get; set; }

        [JsonPropertyName("registrationPort")]
        public string? RegistrationPort { get; set; }

        [JsonPropertyName("imoNumber")]
        public string? ImoNumber { get; set; }

        [JsonPropertyName("vmsDeviceId")]
        public string? VmsDeviceId { get; set; }

        [JsonPropertyName("status")]
        public string? Status { get; set; }
    }
}
