using System.Text.Json.Serialization;

namespace QuanLyTauCa.Application.DTOs
{
    /// <summary>
    /// DTO for User entity, used for Fleet Owner dropdown
    /// Maps to backend GET /users?role=fleet_owner response
    /// </summary>
    public class UserDto
    {
        [JsonPropertyName("id")]
        public required string Id { get; init; }

        [JsonPropertyName("username")]
        public string? Username { get; set; }

        [JsonPropertyName("fullName")]
        public required string FullName { get; set; }

        [JsonPropertyName("email")]
        public string? Email { get; set; }

        [JsonPropertyName("phone")]
        public string? Phone { get; set; }

        [JsonPropertyName("role")]
        public string? Role { get; set; }
    }
}
