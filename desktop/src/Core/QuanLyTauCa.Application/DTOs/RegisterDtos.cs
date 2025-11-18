using System;
using System.Text.Json.Serialization;

namespace QuanLyTauCa.Application.DTOs
{
    public class RegisterUserDto
    {
        public required string Username { get; set; }
        public required string Email { get; set; }
        public required string Password { get; set; }
        public required string ConfirmPassword { get; set; }
        public required string Phone { get; set; }
        public required string FullName { get; set; }
        public required string Role { get; set; }
    }

    public class RegisterResponse
    {
        public required bool Succeeded { get; set; }
        public required string[] Errors { get; set; }
        public required string UserId { get; set; }
        public required string Message { get; set; }
        public RegisterData? Data { get; set; } // Added from RegisterViewModel
    }

    public class UserRoleDto
    {
        public string Value { get; set; } = string.Empty;
        public string Label { get; set; } = string.Empty;
        public string Description { get; set; } = string.Empty;
    }

    public class RegisterData
    {
        public string UserId { get; set; } = "";
        public string Username { get; set; } = "";
        public string Email { get; set; } = "";
        public string? FullName { get; set; }
        public string Role { get; set; } = "";
    }
}
