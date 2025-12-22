using System;
using QuanLyTauCa.Domain.Enums;
using System.Text.Json.Serialization;

namespace QuanLyTauCa.Application.DTOs
{
    public class VesselDto
    {
        [JsonPropertyName("id")]
        public required string Id { get; init; }

        [JsonPropertyName("vesselCode")]
        public required string VesselCode { get; set; }

        [JsonPropertyName("vesselName")]
        public string? VesselName { get; set; }

        [JsonPropertyName("ownerId")]
        public required string OwnerId { get; set; }

        [JsonPropertyName("vesselType")]
        public string? VesselType { get; set; }

        [JsonPropertyName("lengthMeters")]
        [JsonConverter(typeof(StringToDecimalConverter))]
        public decimal? LengthMeters { get; set; }

        [JsonPropertyName("grossTonnage")]
        [JsonConverter(typeof(StringToDecimalConverter))]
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
        public VesselStatus Status { get; set; }

        [JsonPropertyName("createdAt")]
        public DateTime CreatedAt { get; init; }

        [JsonPropertyName("updatedAt")]
        public DateTime UpdatedAt { get; set; }

        [JsonPropertyName("deletedAt")]
        public DateTime? DeletedAt { get; set; }
    }
}
