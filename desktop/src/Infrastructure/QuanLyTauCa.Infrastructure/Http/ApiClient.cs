using System.IO;
using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Serialization;
using Polly;
using Polly.Retry;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Models;
using Microsoft.Extensions.DependencyInjection;
using QuanLyTauCa.Application.Common.Interfaces.Services;
using QuanLyTauCa.Infrastructure.Json;

namespace QuanLyTauCa.Infrastructure.Http;

/// <summary>
/// Triển khai IApiClient với Polly retry logic và auto-refresh token
/// </summary>
public class ApiClient : IApiClient
{
    public const string HttpClientName = "BackendApi";

    private readonly HttpClient _httpClient;
    private readonly ILoggingService _logger;
    private readonly ISecureStorageService _secureStorage;
    private readonly ResiliencePipeline _resiliencePipeline;
    private readonly JsonSerializerOptions _jsonOptions;
    private readonly IServiceProvider _serviceProvider;

    private IAuthService? AuthService => _serviceProvider.GetService<IAuthService>();

    public ApiClient(
        HttpClient httpClient,
        ILoggingService logger,
        ISecureStorageService secureStorage,
        IServiceProvider serviceProvider)
    {
        _httpClient = httpClient;
        _logger = logger;
        _secureStorage = secureStorage;
        _serviceProvider = serviceProvider;

        // Cấu hình JSON serialization (camelCase như backend Node.js)
        _jsonOptions = new JsonSerializerOptions
        {
            PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
            PropertyNameCaseInsensitive = true, // Quan trọng: Cho phép map vesselCode (JSON) -> VesselCode (C#)
            Converters =
            {
                new JsonStringEnumConverter(), // Xử lý các enum chuẩn khác
                new VesselStatusJsonConverter() // Custom converter cho VesselStatus enum
            }
        };

        // Cấu hình Polly resilience pipeline (retry logic)
        _resiliencePipeline = new ResiliencePipelineBuilder()
            .AddRetry(new RetryStrategyOptions
            {
                MaxRetryAttempts = 3,
                Delay = TimeSpan.FromSeconds(1),
                BackoffType = DelayBackoffType.Exponential,
                ShouldHandle = new PredicateBuilder().Handle<HttpRequestException>(),
                OnRetry = args =>
                {
                    _logger.LogWarning(
                        "Retry attempt {AttemptNumber} after {Delay}ms due to: {Exception}",
                        args.AttemptNumber,
                        args.Outcome.Exception?.Message ?? "Unknown error"
                    );
                    return ValueTask.CompletedTask;
                }
            })
            .Build();
    }

    /// <summary>
    /// Đặt Access Token - Updates AuthService directly.
    /// </summary>
    public void SetAccessToken(string? token)
    {
        // Update the token in AuthService (the source of truth)
        // Check duplication to avoid infinite recursion if AuthService calls this
        if (AuthService != null && AuthService.AccessToken != token)
        {
            AuthService.SetAccessToken(token);
        }
        
        if (!string.IsNullOrEmpty(token))
        {
            _logger.LogDebug($"✅  Token refresh/set request processed.");
        }
    }

    private HttpRequestMessage CreateRequest(HttpMethod method, string endpoint, HttpContent? content = null)
    {
        var request = new HttpRequestMessage(method, endpoint);
        if (content != null) request.Content = content;

        var token = AuthService?.AccessToken;
        if (!string.IsNullOrEmpty(token))
        {
            request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", token);
            _logger.LogDebug($"✅ Attaching token to request: {token.Substring(0, Math.Min(10, token.Length))}...");
        }
        else
        {
            _logger.LogDebug("⚠️ No token available to attach.");
        }
        return request;
    }

    public async Task<T> GetAsync<T>(string endpoint, CancellationToken cancellationToken = default)
    {
        return await _resiliencePipeline.ExecuteAsync(async ct =>
        {
            using var request = CreateRequest(HttpMethod.Get, endpoint);
            var response = await _httpClient.SendAsync(request, ct);
            return await HandleResponseAsync<T>(response, ct);
        }, cancellationToken);
    }

    public async Task<T> PostAsync<T>(string endpoint, object data, CancellationToken cancellationToken = default)
    {
        return await _resiliencePipeline.ExecuteAsync(async ct =>
        {
            _logger.LogDebug("POST request to: {Endpoint}", endpoint);
            using var request = CreateRequest(HttpMethod.Post, endpoint, JsonContent.Create(data, options: _jsonOptions));
            var response = await _httpClient.SendAsync(request, ct);
            _logger.LogDebug("POST response status: {StatusCode}", response.StatusCode);
            return await HandleResponseAsync<T>(response, ct);
        }, cancellationToken);
    }

    public async Task<T> PutAsync<T>(string endpoint, object data, CancellationToken cancellationToken = default)
    {
        return await _resiliencePipeline.ExecuteAsync(async ct =>
        {
            using var request = CreateRequest(HttpMethod.Put, endpoint, JsonContent.Create(data, options: _jsonOptions));
            var response = await _httpClient.SendAsync(request, ct);
            return await HandleResponseAsync<T>(response, ct);
        }, cancellationToken);
    }

    public async Task<T> PatchAsync<T>(string endpoint, object? data, CancellationToken cancellationToken = default)
    {
        return await _resiliencePipeline.ExecuteAsync(async ct =>
        {
            using var request = CreateRequest(HttpMethod.Patch, endpoint, data != null ? JsonContent.Create(data, options: _jsonOptions) : null);
            var response = await _httpClient.SendAsync(request, ct);
            return await HandleResponseAsync<T>(response, ct);
        }, cancellationToken);
    }

    public async Task DeleteAsync(string endpoint, CancellationToken cancellationToken = default)
    {
        await _resiliencePipeline.ExecuteAsync(async ct =>
        {
            using var request = CreateRequest(HttpMethod.Delete, endpoint);
            var response = await _httpClient.SendAsync(request, ct);
            response.EnsureSuccessStatusCode();
            return Task.CompletedTask;
        }, cancellationToken);
    }

    public async Task<T> RegisterAsync<T>(object registerDto, string endpoint = "api/auth/register", CancellationToken cancellationToken = default)
    {
        _logger.LogDebug("POST register request to: {Endpoint}", endpoint);
        return await PostAsync<T>(endpoint, registerDto, cancellationToken);
    }

    public async Task<bool> CheckUsernameExistsAsync(string username, CancellationToken cancellationToken = default)
    {
        try
        {
            var endpoint = $"api/auth/check-username/{Uri.EscapeDataString(username)}";
            _logger.LogDebug("GET request to: {Endpoint}", endpoint);
            
            using var request = CreateRequest(HttpMethod.Get, endpoint);
            var response = await _httpClient.SendAsync(request, cancellationToken);
            
            if (!response.IsSuccessStatusCode)
            {
                _logger.LogWarning("Check username API returned {StatusCode}", response.StatusCode);
                return false; // If API fails, don't block user
            }

            var jsonResponse = await response.Content.ReadFromJsonAsync<CheckAvailabilityResponse>(_jsonOptions, cancellationToken);
            // Return true if username EXISTS (not available)
            return !(jsonResponse?.Available ?? true);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error checking username availability");
            return false; // If error, don't block user
        }
    }

    public async Task<bool> CheckEmailExistsAsync(string email, CancellationToken cancellationToken = default)
    {
        try
        {
            var endpoint = $"api/auth/check-email/{Uri.EscapeDataString(email)}";
            _logger.LogDebug("GET request to: {Endpoint}", endpoint);
            
            using var request = CreateRequest(HttpMethod.Get, endpoint);
            var response = await _httpClient.SendAsync(request, cancellationToken);
            
            if (!response.IsSuccessStatusCode)
            {
                _logger.LogWarning("Check email API returned {StatusCode}", response.StatusCode);
                return false; // If API fails, don't block user
            }

            var jsonResponse = await response.Content.ReadFromJsonAsync<CheckAvailabilityResponse>(_jsonOptions, cancellationToken);
            // Return true if email EXISTS (not available)
            return !(jsonResponse?.Available ?? true);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error checking email availability");
            return false; // If error, don't block user
        }
    }

    public async Task<T> GetVesselsAsync<T>(object queryParams, CancellationToken cancellationToken = default)
    {
        // Build query string from object properties
        var queryString = BuildQueryString(queryParams);
        var endpoint = $"api/vessels{queryString}";
        _logger.LogDebug("GET vessels request to: {Endpoint}", endpoint);
        return await GetAsync<T>(endpoint, cancellationToken);
    }

    public async Task<T> GetVesselByIdAsync<T>(string vesselId, CancellationToken cancellationToken = default)
    {
            var endpoint = $"api/vessels/{vesselId}";
            _logger.LogDebug("GET vessel by ID request to: {Endpoint}", endpoint);
            return await GetAsync<T>(endpoint, cancellationToken);
    }

    public async Task<GenericApiResponse> ChangePasswordAsync(
        string currentPassword,
        string newPassword,
        CancellationToken cancellationToken = default)
    {
        var payload = new ChangePasswordRequest
        {
            OldPassword = currentPassword,
            NewPassword = newPassword
        };

        _logger.LogInformation("Sending change password request");
        return await PutAsync<GenericApiResponse>("api/auth/change-password", payload, cancellationToken);
    }

    public async Task<UserProfileResponse> GetCurrentUserProfileAsync(CancellationToken cancellationToken = default)
    {
        const string endpoint = "api/users/profile";
        _logger.LogDebug("Fetching current user profile from {Endpoint}", endpoint);
        return await GetAsync<UserProfileResponse>(endpoint, cancellationToken);
    }

    public async Task<UserProfileResponse> UpdateUserProfileAsync(
        UpdateUserProfileRequest request,
        CancellationToken cancellationToken = default)
    {
        const string endpoint = "api/auth/profile";
        _logger.LogInformation("Updating user profile");
        return await PutAsync<UserProfileResponse>(endpoint, request, cancellationToken);
    }

    public async Task<AvatarUploadResponse> UploadAvatarAsync(
        Stream avatarStream,
        string fileName,
        CancellationToken cancellationToken = default)
    {
        return await _resiliencePipeline.ExecuteAsync(async ct =>
        {
            const string endpoint = "api/users/avatar";
            _logger.LogInformation("Uploading avatar {FileName}", fileName);

            using var content = new MultipartFormDataContent();
            var fileContent = new StreamContent(avatarStream);
            fileContent.Headers.ContentType = new MediaTypeHeaderValue(GetContentType(fileName));
            content.Add(fileContent, "avatar", fileName);

            using var request = CreateRequest(HttpMethod.Post, endpoint, content);
            var response = await _httpClient.SendAsync(request, ct);
            return await HandleResponseAsync<AvatarUploadResponse>(response, ct);
        }, cancellationToken);
    }

    public async Task<ManagedUserListResponse> GetManagedUsersAsync(
        AdminUserQueryParameters query,
        CancellationToken cancellationToken = default)
    {
        var queryString = BuildQueryString(query.ToQueryObject());
        var endpoint = $"api/admin/users{queryString}";
        _logger.LogDebug("GET managed users from {Endpoint}", endpoint);
        return await GetAsync<ManagedUserListResponse>(endpoint, cancellationToken);
    }

    public async Task<ManagedUserResponse> CreateManagedUserAsync(
        CreateManagedUserRequest request,
        CancellationToken cancellationToken = default)
    {
        const string endpoint = "api/admin/users";
        _logger.LogInformation("Creating managed user {Username}", request.Username);
        return await PostAsync<ManagedUserResponse>(endpoint, request, cancellationToken);
    }

    public async Task<ManagedUserResponse> UpdateManagedUserAsync(
        string userId,
        UpdateManagedUserRequest request,
        CancellationToken cancellationToken = default)
    {
        var endpoint = $"api/admin/users/{userId}";
        _logger.LogInformation("Updating managed user {UserId}", userId);
        return await PutAsync<ManagedUserResponse>(endpoint, request, cancellationToken);
    }

    public async Task<ManagedUserPasswordResponse> ResetManagedUserPasswordAsync(
        string userId,
        CancellationToken cancellationToken = default)
    {
        var endpoint = $"api/admin/users/{userId}/password";
        _logger.LogInformation("Resetting password for managed user {UserId}", userId);
        return await PostAsync<ManagedUserPasswordResponse>(endpoint, new { }, cancellationToken);
    }

    public async Task<ManagedUserResponse> UpdateManagedUserStatusAsync(
        string userId,
        UpdateManagedUserStatusRequest request,
        CancellationToken cancellationToken = default)
    {
        var endpoint = $"api/admin/users/{userId}/status";
        _logger.LogInformation("Updating status for managed user {UserId} -> {Status}", userId, request.IsActive);
        return await PutAsync<ManagedUserResponse>(endpoint, request, cancellationToken);
    }

    public async Task DeleteManagedUserAsync(
        string userId,
        CancellationToken cancellationToken = default)
    {
        var endpoint = $"api/admin/users/{userId}";
        _logger.LogInformation("Deleting managed user {UserId}", userId);
        await DeleteAsync(endpoint, cancellationToken);
    }

    public async Task<T> GetVesselTrackingCurrentAsync<T>(string vesselId, CancellationToken cancellationToken = default)
    {
        var endpoint = $"api/vessels/{vesselId}/tracking/current";
        _logger.LogDebug("GET vessel tracking current for {VesselId}", vesselId);
        return await GetAsync<T>(endpoint, cancellationToken);
    }

    public async Task<T> GetAllVesselsTrackingAsync<T>(CancellationToken cancellationToken = default)
    {
        const string endpoint = "api/vessels/tracking/all";
        _logger.LogDebug("GET all vessels tracking positions");
        return await GetAsync<T>(endpoint, cancellationToken);
    }

    public async Task<T> GetGeofenceZonesAsync<T>(bool? isActive = true, CancellationToken cancellationToken = default)
    {
        var queryString = isActive.HasValue ? $"?isActive={isActive.Value.ToString().ToLower()}" : "";
        var endpoint = $"api/geofence{queryString}";
        _logger.LogDebug("GET geofence zones with query: {Query}", queryString);
        return await GetAsync<T>(endpoint, cancellationToken);
    }

    private static string GetContentType(string fileName)
    {
        var extension = Path.GetExtension(fileName)?.ToLowerInvariant();
        return extension switch
        {
            ".png" => "image/png",
            ".jpg" or ".jpeg" => "image/jpeg",
            ".gif" => "image/gif",
            _ => "application/octet-stream"
        };
    }

    /// <summary>
    /// Build query string from anonymous object properties
    /// </summary>
    private string BuildQueryString(object queryParams)
    {
        var properties = queryParams.GetType().GetProperties();
        var queryParts = new List<string>();

        foreach (var prop in properties)
        {
            var value = prop.GetValue(queryParams);
            if (value != null)
            {
                var stringValue = value.ToString();
                if (!string.IsNullOrEmpty(stringValue))
                {
                    queryParts.Add($"{prop.Name}={Uri.EscapeDataString(stringValue)}");
                }
            }
        }

        return queryParts.Count > 0 ? "?" + string.Join("&", queryParts) : string.Empty;
    }

    /// <summary>
    /// Xử lý response và tự động refresh token nếu gặp 401
    /// </summary>
    private async Task<T> HandleResponseAsync<T>(HttpResponseMessage response, CancellationToken cancellationToken)
    {
        // Nếu 401 Unauthorized, thử refresh token (chỉ cho các endpoint yêu cầu auth)
        var requestPath = response.RequestMessage?.RequestUri?.AbsolutePath?.ToLowerInvariant();
        var shouldTryRefresh =
            response.StatusCode == HttpStatusCode.Unauthorized &&
            !string.IsNullOrEmpty(AuthService?.AccessToken) &&
            requestPath != null &&
            !requestPath.EndsWith("/api/auth/login") &&
            !requestPath.EndsWith("/api/auth/register") &&
            !requestPath.EndsWith("/api/auth/refresh-token") &&
            !requestPath.EndsWith("/api/auth/forgot-password") &&
            !requestPath.EndsWith("/api/auth/reset-password");

        if (shouldTryRefresh)
        {
            _logger.LogWarning("Received 401 Unauthorized, attempting token refresh");
            
            var refreshed = await TryRefreshTokenAsync(cancellationToken);
            
            if (refreshed)
            {
                // Thử lại request với token mới
                _logger.LogInformation("Token refreshed, retrying original request");
                var originalRequest = response.RequestMessage!;
                var retryResponse = await _httpClient.SendAsync(
                    new HttpRequestMessage(originalRequest.Method, originalRequest.RequestUri)
                    {
                        Content = originalRequest.Content
                    },
                    cancellationToken
                );
                
                if (!retryResponse.IsSuccessStatusCode)
                {
                    var errorContent = await retryResponse.Content.ReadAsStringAsync(cancellationToken);
                    _logger.LogWarning("Retry request failed with status {StatusCode}", retryResponse.StatusCode);
                    throw new HttpRequestException(
                        $"Request failed with status {retryResponse.StatusCode}: {errorContent}");
                }
                
                var result = await retryResponse.Content.ReadFromJsonAsync<T>(_jsonOptions, cancellationToken);
                return result ?? throw new InvalidOperationException("Response deserialization returned null");
            }
            // Refresh thất bại, throw để buộc người dùng đăng nhập lại
            _logger.LogWarning("Token refresh failed, user needs to login again");
            throw new UnauthorizedAccessException("Session expired. Please login again.");
        }

        // Xử lý các status code khác
        if (!response.IsSuccessStatusCode)
        {
            var errorContent = await response.Content.ReadAsStringAsync(cancellationToken);
            _logger.LogWarning("API request failed with status {StatusCode}", response.StatusCode);
            
            // Try parse error response to extract backend message
            try
            {
                var errorResponse = JsonSerializer.Deserialize<ErrorResponse>(errorContent, _jsonOptions);
                if (errorResponse?.Error?.Message != null)
                {
                    // Throw với message từ backend (ưu tiên backend message)
                    var exception = new HttpRequestException(errorResponse.Error.Message);
                    // Attach status code và error code để caller xử lý
                    exception.Data["StatusCode"] = (int)response.StatusCode;
                    exception.Data["ErrorCode"] = errorResponse.Error.Code;
                    throw exception;
                }
            }
            catch (JsonException)
            {
                // If JSON parse fails, use raw content
            }
            
            // Fallback: throw với generic message
            throw new HttpRequestException(
                $"{(int)response.StatusCode} {response.ReasonPhrase}: {errorContent}");
        }
        
        // Log raw success response for debugging
        var rawResponseContent = await response.Content.ReadAsStringAsync(cancellationToken);
        _logger.LogDebug("Raw API success response: {Content}", rawResponseContent);

        // Check if backend returned an error in JSON (status: "fail") even though HTTP status is 200
        try
        {
            using var jsonDoc = JsonDocument.Parse(rawResponseContent);
            if (jsonDoc.RootElement.TryGetProperty("status", out var statusProp))
            {
                var status = statusProp.GetString();
                if (status == "fail" || status == "error")
                {
                    // Backend error - extract message
                    var message = jsonDoc.RootElement.TryGetProperty("message", out var msgProp)
                        ? msgProp.GetString()
                        : "Unknown error";
                    
                    _logger.LogWarning("Backend returned error status: {Message}", message);
                    throw new HttpRequestException(message ?? "API request failed");
                }
            }
        }
        catch (JsonException)
        {
            // If we can't parse as JSON, continue with normal deserialization
            _logger.LogDebug("Could not parse response as JSON status check, proceeding with deserialization");
        }

        // Now, deserialize from the raw string
        var responseResult = JsonSerializer.Deserialize<T>(rawResponseContent, _jsonOptions);
        return responseResult ?? throw new InvalidOperationException("Response deserialization returned null");
    }

    // ===========================
    // Trip Management API Methods
    // ===========================

    public async Task<T> GetTripsAsync<T>(object queryParams, CancellationToken cancellationToken = default)
    {
        var queryString = BuildQueryString(queryParams);
        var endpoint = $"api/trips/planning{queryString}";
        return await GetAsync<T>(endpoint, cancellationToken);
    }

    public async Task<T> GetTripByIdAsync<T>(string tripId, CancellationToken cancellationToken = default)
    {
        var endpoint = $"api/trips/planning/{tripId}";
        return await GetAsync<T>(endpoint, cancellationToken);
    }

    public async Task<T> ApproveTripAsync<T>(string tripId, object payload, CancellationToken cancellationToken = default)
    {
        var endpoint = $"api/trips/planning/{tripId}/approve";
        return await PatchAsync<T>(endpoint, payload, cancellationToken);
    }

    public async Task<T> RejectTripAsync<T>(string tripId, object payload, CancellationToken cancellationToken = default)
    {
        var endpoint = $"api/trips/planning/{tripId}/reject";
        return await PatchAsync<T>(endpoint, payload, cancellationToken);
    }

    public async Task<T> GetTripFishingLogsAsync<T>(string tripId, CancellationToken cancellationToken = default)
    {
        var endpoint = $"api/trips/fishing-logs/trip/{tripId}";
        return await GetAsync<T>(endpoint, cancellationToken);
    }

    public async Task<T> SubmitTripForApprovalAsync<T>(string tripId, CancellationToken cancellationToken = default)
    {
        var endpoint = $"api/trips/planning/{tripId}/submit";
        _logger.LogInformation("Submitting trip {TripId} for approval", tripId);
        return await PatchAsync<T>(endpoint, null, cancellationToken);
    }

    public async Task<T> StartTripAsync<T>(string tripId, CancellationToken cancellationToken = default)
    {
        var endpoint = $"api/trips/planning/{tripId}/start";
        _logger.LogInformation("Starting trip {TripId}", tripId);
        return await PatchAsync<T>(endpoint, null, cancellationToken);
    }

    public async Task<T> CompleteTripAsync<T>(string tripId, CancellationToken cancellationToken = default)
    {
        var endpoint = $"api/trips/planning/{tripId}/complete";
        _logger.LogInformation("Completing trip {TripId}", tripId);
        return await PatchAsync<T>(endpoint, null, cancellationToken);
    }

    public async Task<T> GetTripCrewAsync<T>(string tripId, CancellationToken cancellationToken = default)
    {
        var endpoint = $"api/trips/planning/{tripId}/crew";
        _logger.LogDebug("Fetching crew for trip {TripId}", tripId);
        return await GetAsync<T>(endpoint, cancellationToken);
    }

    /// <summary>
    /// Thử refresh access token bằng refresh token
    /// </summary>
    private async Task<bool> TryRefreshTokenAsync(CancellationToken cancellationToken)
    {
        try
        {
            // Lấy refresh token từ secure storage
            var refreshToken = await _secureStorage.GetAsync("refresh_token");
            
            if (string.IsNullOrEmpty(refreshToken))
            {
                _logger.LogWarning("No refresh token found in secure storage");
                return false;
            }

            // Tạm thời xóa Authorization header để gọi refresh endpoint
            _httpClient.DefaultRequestHeaders.Authorization = null;

            // Gọi API refresh token
            var response = await _httpClient.PostAsJsonAsync(
                "api/auth/refresh-token",
                new { refreshToken },
                _jsonOptions,
                cancellationToken
            );

            if (!response.IsSuccessStatusCode)
            {
                _logger.LogWarning("Refresh token API returned {StatusCode}", response.StatusCode);
                return false;
            }

            var result = await response.Content.ReadFromJsonAsync<RefreshTokenResponse>(_jsonOptions, cancellationToken);
            
            if (result?.Data?.AccessToken == null)
            {
                _logger.LogWarning("Refresh token response missing access token");
                return false;
            }

            // Cập nhật access token mới
            SetAccessToken(result.Data.AccessToken);

            // Cập nhật refresh token mới (nếu backend trả về)
            if (!string.IsNullOrEmpty(result.Data.RefreshToken))
            {
                await _secureStorage.SaveAsync("refresh_token", result.Data.RefreshToken);
                _logger.LogDebug("New refresh token saved to secure storage");
            }

            _logger.LogInformation("Token refresh successful");
            return true;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Exception during token refresh");
            return false;
        }
    }
}

/// <summary>
/// Response model cho refresh token API
/// </summary>
internal class RefreshTokenResponse
{
    public bool Success { get; set; }
    public RefreshTokenData? Data { get; set; }
}

internal class RefreshTokenData
{
    public string? AccessToken { get; set; }
    public string? RefreshToken { get; set; }
}

/// <summary>
/// Error response model from backend
/// </summary>
internal class ErrorResponse
{
    public bool Success { get; set; }
    public ErrorDetail? Error { get; set; }
}

internal class ErrorDetail
{
    public string? Code { get; set; }
    public string? Message { get; set; }
}

/// <summary>
/// Check username/email availability response model
/// </summary>
internal class CheckAvailabilityResponse
{
    public bool Success { get; set; }
    public bool Available { get; set; }
    public string? Message { get; set; }
}

internal class ChangePasswordRequest
{
    public string OldPassword { get; set; } = string.Empty;
    public string NewPassword { get; set; } = string.Empty;
}
