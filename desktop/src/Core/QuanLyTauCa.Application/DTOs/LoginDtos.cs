using System;
using System.Text.Json.Serialization;

namespace QuanLyTauCa.Application.DTOs
{
    public class LoginRequest
    {
        [JsonPropertyName("username")]
        [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
        public string? Username { get; set; }

        [JsonPropertyName("email")]
        [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
        public string? Email { get; set; }

        [JsonPropertyName("password")]
        public string Password { get; set; } = "";

        [JsonPropertyName("rememberMe")]
        public bool? RememberMe { get; set; }
    }

    public class LoginResponse
    {
        public string Status { get; set; } = "";
        public LoginData? Data { get; set; }
        public string? Message { get; set; }
    }

    public class LoginData
    {
        public string AccessToken { get; set; } = "";
        public string RefreshToken { get; set; } = "";
        public UserData? User { get; set; }
    }

    public class UserData
    {
        [JsonPropertyName("id")] // Map 'id' from JSON to UserId
        public string UserId { get; set; } = "";
        public string Username { get; set; } = "";
        public string? Email { get; set; }
        public string? FullName { get; set; }
        public string? Phone { get; set; }
        public string Role { get; set; } = "";
        public string? AvatarUrl { get; set; }
        public bool IsActive { get; set; } // Added to match backend
        public DateTime? LastLogin { get; set; } // Added to match backend
        public DateTime? CreatedAt { get; set; } // Added to match backend
        public DateTime? UpdatedAt { get; set; } // Added to match backend
        public DateTime? DeletedAt { get; set; } // Added to match backend
    }
}
