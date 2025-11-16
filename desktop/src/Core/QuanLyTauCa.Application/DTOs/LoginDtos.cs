using System;
using System.Text.Json.Serialization;

namespace QuanLyTauCa.Application.DTOs
{
    public class LoginRequest
    {
        public string Username { get; set; } = "";
        public string Password { get; set; } = "";
    }

    public class LoginResponse
    {
        public bool Success { get; set; }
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
        public string UserId { get; set; } = "";
        public string Username { get; set; } = "";
        public string? Email { get; set; }
        public string? FullName { get; set; }
        public string? Phone { get; set; }
        public string Role { get; set; } = "";
        public string? AvatarUrl { get; set; }
    }
}
