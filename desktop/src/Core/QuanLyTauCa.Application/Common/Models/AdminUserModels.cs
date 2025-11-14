using System;
using System.Collections.Generic;
using System.Text.Json.Serialization;

namespace QuanLyTauCa.Application.Common.Models;

public class ManagedUserListResponse
{
    public bool Success { get; set; }
    public ManagedUserListData? Data { get; set; }
    public string? Message { get; set; }
}

public class ManagedUserListData
{
    [JsonPropertyName("users")]
    public List<ManagedUserDto> Users { get; set; } = new();

    [JsonPropertyName("total")]
    public int Total { get; set; }

    [JsonPropertyName("page")]
    public int Page { get; set; }

    [JsonPropertyName("limit")]
    public int Limit { get; set; }

    [JsonPropertyName("total_pages")]
    public int TotalPages { get; set; }
}

public class ManagedUserDto
{
    [JsonPropertyName("user_id")]
    public string UserId { get; set; } = string.Empty;

    [JsonPropertyName("username")]
    public string Username { get; set; } = string.Empty;

    [JsonPropertyName("full_name")]
    public string? FullName { get; set; }

    [JsonPropertyName("email")]
    public string? Email { get; set; }

    [JsonPropertyName("phone")]
    public string? Phone { get; set; }

    [JsonPropertyName("role")]
    public string Role { get; set; } = string.Empty;

    [JsonPropertyName("is_active")]
    public bool IsActive { get; set; }

    [JsonPropertyName("temporary_password")]
    public string? TemporaryPassword { get; set; }

    [JsonPropertyName("created_at")]
    public DateTime CreatedAt { get; set; }

    [JsonPropertyName("updated_at")]
    public DateTime? UpdatedAt { get; set; }
}

public class ManagedUserResponse
{
    public bool Success { get; set; }
    public ManagedUserDto? Data { get; set; }
    public string? Message { get; set; }
}

public class ManagedUserPasswordResponse
{
    public bool Success { get; set; }
    public ManagedUserPasswordData? Data { get; set; }
    public string? Message { get; set; }
}

public class ManagedUserPasswordData
{
    [JsonPropertyName("user_id")]
    public string UserId { get; set; } = string.Empty;

    [JsonPropertyName("username")]
    public string Username { get; set; } = string.Empty;

    [JsonPropertyName("temporary_password")]
    public string TemporaryPassword { get; set; } = string.Empty;
}

public class CreateManagedUserRequest
{
    [JsonPropertyName("username")]
    public string Username { get; set; } = string.Empty;

    [JsonPropertyName("full_name")]
    public string FullName { get; set; } = string.Empty;

    [JsonPropertyName("email")]
    public string? Email { get; set; }

    [JsonPropertyName("phone")]
    public string? Phone { get; set; }

    [JsonPropertyName("role")]
    public string Role { get; set; } = string.Empty;

    [JsonPropertyName("is_active")]
    public bool IsActive { get; set; } = true;
}

public class UpdateManagedUserRequest
{
    [JsonPropertyName("email")]
    public string? Email { get; set; }

    [JsonPropertyName("phone")]
    public string? Phone { get; set; }

    [JsonPropertyName("full_name")]
    public string? FullName { get; set; }

    [JsonPropertyName("is_active")]
    public bool? IsActive { get; set; }
}

public class UpdateManagedUserStatusRequest
{
    [JsonPropertyName("is_active")]
    public bool IsActive { get; set; }
}

public class AdminUserQueryParameters
{
    public int Page { get; set; } = 1;
    public int Limit { get; set; } = 10;
    public string? Role { get; set; }
    public string? Status { get; set; }
    public string? Search { get; set; }

    public object ToQueryObject() => new
    {
        page = Page,
        limit = Limit,
        role = Role,
        status = Status,
        search = Search
    };
}
