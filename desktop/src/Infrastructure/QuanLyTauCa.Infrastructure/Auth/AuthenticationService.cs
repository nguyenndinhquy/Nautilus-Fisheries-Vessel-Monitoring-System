using System;
using System.Linq;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;
using QuanLyTauCa.Application.Common.Interfaces;

namespace QuanLyTauCa.Infrastructure.Auth;

/// <summary>
/// Implementation of authentication service that extracts user information from JWT tokens
/// Thread-safe and accessible across ViewModels
/// Uses manual JWT decoding to avoid external dependencies
/// </summary>
public class AuthenticationService : IAuthenticationService
{
    private readonly ISecureStorageService _secureStorage;

    public AuthenticationService(ISecureStorageService secureStorage)
    {
        _secureStorage = secureStorage;
    }

    public async Task<string?> GetCurrentUserIdAsync()
    {
        var payload = await GetTokenPayloadAsync();
        if (!payload.HasValue) return null;

        if (payload.Value.TryGetProperty("userId", out var userIdProp))
            return userIdProp.GetString();
        if (payload.Value.TryGetProperty("sub", out var subProp))
            return subProp.GetString();

        return null;
    }

    public async Task<string?> GetCurrentUserRoleAsync()
    {
        var payload = await GetTokenPayloadAsync();
        if (!payload.HasValue) return null;

        if (payload.Value.TryGetProperty("role", out var roleProp))
            return roleProp.GetString();

        return null;
    }

    public async Task<string?> GetCurrentUsernameAsync()
    {
        var payload = await GetTokenPayloadAsync();
        if (!payload.HasValue) return null;

        if (payload.Value.TryGetProperty("username", out var usernameProp))
            return usernameProp.GetString();

        return null;
    }

    public async Task<bool> IsAuthenticatedAsync()
    {
        try
        {
            var token = await _secureStorage.GetAsync("access_token");
            if (string.IsNullOrEmpty(token))
                return false;

            var payload = await GetTokenPayloadAsync();
            if (!payload.HasValue)
                return false;

            // Check if token is expired
            if (payload.Value.TryGetProperty("exp", out var expProp))
            {
                var expTimestamp = expProp.GetInt64();
                var expiryTime = DateTimeOffset.FromUnixTimeSeconds(expTimestamp).UtcDateTime;
                return expiryTime > DateTime.UtcNow;
            }

            return true; // No expiry claim, assume valid
        }
        catch
        {
            return false;
        }
    }

    public async Task ClearAuthenticationAsync()
    {
        await _secureStorage.RemoveAsync("access_token");
        await _secureStorage.RemoveAsync("refresh_token");
    }

    /// <summary>
    /// Helper method to extract payload from JWT token using base64 decoding
    /// JWT format: header.payload.signature
    /// </summary>
    private async Task<JsonElement?> GetTokenPayloadAsync()
    {
        try
        {
            var token = await _secureStorage.GetAsync("access_token");
            if (string.IsNullOrEmpty(token))
                return null;

            // JWT has 3 parts separated by dots
            var parts = token.Split('.');
            if (parts.Length != 3)
                return null;

            // Decode the payload (second part)
            var payload = parts[1];
            
            // JWT uses base64url encoding, need to convert to standard base64
            var base64 = payload.Replace('-', '+').Replace('_', '/');
            
            // Add padding if necessary
            switch (base64.Length % 4)
            {
                case 2: base64 += "=="; break;
                case 3: base64 += "="; break;
            }

            var bytes = Convert.FromBase64String(base64);
            var json = Encoding.UTF8.GetString(bytes);

            var document = JsonDocument.Parse(json);
            return document.RootElement;
        }
        catch
        {
            return null;
        }
    }
}
