using System;
using System.Text.Json.Serialization;

namespace QuanLyTauCa.Application.DTOs
{
    public class RegisterUserDto
    {
        public string Username { get; set; }
        public string Email { get; set; }
        public string Password { get; set; }
        public string ConfirmPassword { get; set; }
        public string Phone { get; set; }
        public string FullName { get; set; }
        public string Role { get; set; }
    }

    public class RegisterResponse
    {
        public bool Succeeded { get; set; }
        public string[] Errors { get; set; } = Array.Empty<string>();
        public string UserId { get; set; }
        public string Message { get; set; }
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
