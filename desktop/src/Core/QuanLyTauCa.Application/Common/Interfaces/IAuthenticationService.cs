using System.Threading.Tasks;

namespace QuanLyTauCa.Application.Common.Interfaces;

/// <summary>
/// Service for managing authentication state and extracting user information from JWT tokens
/// </summary>
public interface IAuthenticationService
{
    /// <summary>
    /// Get the current user's ID from the stored JWT token
    /// </summary>
    Task<string?> GetCurrentUserIdAsync();

    /// <summary>
    /// Get the current user's role from the stored JWT token
    /// </summary>
    Task<string?> GetCurrentUserRoleAsync();

    /// <summary>
    /// Get the current user's username from the stored JWT token
    /// </summary>
    Task<string?> GetCurrentUsernameAsync();

    /// <summary>
    /// Check if the user is currently authenticated (has a valid token)
    /// </summary>
    Task<bool> IsAuthenticatedAsync();

    /// <summary>
    /// Clear authentication state (logout)
    /// </summary>
    Task ClearAuthenticationAsync();
}
