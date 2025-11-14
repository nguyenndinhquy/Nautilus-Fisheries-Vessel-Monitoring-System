using System.Text.Json.Serialization;

namespace QuanLyTauCa.Application.Features.Auth.DTOs;

public class RegisterResponse
{
    [JsonPropertyName("success")]
    public bool Success { get; set; }

    [JsonPropertyName("data")]
    public RegisterData? Data { get; set; }

    [JsonPropertyName("message")]
    public string? Message { get; set; }
}

public class RegisterData
{
    [JsonPropertyName("user_id")]
    public string UserId { get; set; } = string.Empty;

    [JsonPropertyName("username")]
    public string Username { get; set; } = string.Empty;

    [JsonPropertyName("email")]
    public string Email { get; set; } = string.Empty;

    [JsonPropertyName("full_name")]
    public string? FullName { get; set; }

    [JsonPropertyName("role")]
    public string Role { get; set; } = string.Empty;
}
