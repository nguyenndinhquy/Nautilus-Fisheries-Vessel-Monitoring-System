using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Polly;
using Polly.Retry;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Infrastructure.Json;

namespace QuanLyTauCa.Infrastructure.Http;

/// <summary>
/// Triển khai IApiClient với Polly retry logic và auto-refresh token
/// </summary>
public class ApiClient : IApiClient
{
    private readonly HttpClient _httpClient;
    private readonly ILoggingService _logger;
    private readonly ISecureStorageService _secureStorage;
    private readonly ResiliencePipeline _resiliencePipeline;
    private readonly JsonSerializerOptions _jsonOptions;

    // In-memory access token (không lưu vào disk)
    private string? _accessToken;

    public ApiClient(
        HttpClient httpClient,
        ILoggingService logger,
        ISecureStorageService secureStorage)
    {
        _httpClient = httpClient;
        _logger = logger;
        _secureStorage = secureStorage;

        // Cấu hình JSON serialization (camelCase như backend Node.js)
        _jsonOptions = new JsonSerializerOptions
        {
            PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
            PropertyNameCaseInsensitive = true,
            Converters =
            {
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
                        args.RetryDelay.TotalMilliseconds,
                        args.Outcome.Exception?.Message ?? "Unknown error"
                    );
                    return ValueTask.CompletedTask;
                }
            })
            .Build();
    }

    /// <summary>
    /// Đặt Access Token (thường được gọi sau khi đăng nhập thành công)
    /// </summary>
    public void SetAccessToken(string? token)
    {
        _accessToken = token;
        
        if (!string.IsNullOrEmpty(token))
        {
            _httpClient.DefaultRequestHeaders.Authorization = 
                new AuthenticationHeaderValue("Bearer", token);
            _logger.LogDebug("Access token set in ApiClient");
        }
        else
        {
            _httpClient.DefaultRequestHeaders.Authorization = null;
            _logger.LogDebug("Access token removed from ApiClient");
        }
    }

    public async Task<T> GetAsync<T>(string endpoint, CancellationToken cancellationToken = default)
    {
        return await _resiliencePipeline.ExecuteAsync(async ct =>
        {
            var response = await _httpClient.GetAsync(endpoint, ct);
            return await HandleResponseAsync<T>(response, ct);
        }, cancellationToken);
    }

    public async Task<T> PostAsync<T>(string endpoint, object data, CancellationToken cancellationToken = default)
    {
        return await _resiliencePipeline.ExecuteAsync(async ct =>
        {
            _logger.LogDebug("POST request to: {Endpoint}", endpoint);
            var response = await _httpClient.PostAsJsonAsync(endpoint, data, _jsonOptions, ct);
            _logger.LogDebug("POST response status: {StatusCode}", response.StatusCode);
            return await HandleResponseAsync<T>(response, ct);
        }, cancellationToken);
    }

    public async Task<T> PutAsync<T>(string endpoint, object data, CancellationToken cancellationToken = default)
    {
        return await _resiliencePipeline.ExecuteAsync(async ct =>
        {
            var response = await _httpClient.PutAsJsonAsync(endpoint, data, _jsonOptions, ct);
            return await HandleResponseAsync<T>(response, ct);
        }, cancellationToken);
    }

    public async Task DeleteAsync(string endpoint, CancellationToken cancellationToken = default)
    {
        await _resiliencePipeline.ExecuteAsync(async ct =>
        {
            var response = await _httpClient.DeleteAsync(endpoint, ct);
            response.EnsureSuccessStatusCode();
            return Task.CompletedTask;
        }, cancellationToken);
    }

    /// <summary>
    /// Xử lý response và tự động refresh token nếu gặp 401
    /// </summary>
    private async Task<T> HandleResponseAsync<T>(HttpResponseMessage response, CancellationToken cancellationToken)
    {
        // Nếu 401 Unauthorized, thử refresh token
        if (response.StatusCode == HttpStatusCode.Unauthorized)
        {
            _logger.LogWarning("Received 401 Unauthorized, attempting token refresh");
            
            var refreshed = await TryRefreshTokenAsync(cancellationToken);
            
            if (refreshed)
            {
                // Thử lại request với token mới
                _logger.LogInformation("Token refreshed, retrying original request");
                var originalRequest = response.RequestMessage!;
                var retryResponse = await _httpClient.SendAsync(
                    new HttpRequestMessage(originalRequest.Method, originalRequest.RequestUri),
                    cancellationToken
                );
                
                retryResponse.EnsureSuccessStatusCode();
                return await retryResponse.Content.ReadFromJsonAsync<T>(_jsonOptions, cancellationToken)
                    ?? throw new InvalidOperationException("Response deserialization returned null");
            }
            else
            {
                // Refresh thất bại, throw để buộc người dùng đăng nhập lại
                _logger.LogWarning("Token refresh failed, user needs to login again");
                throw new UnauthorizedAccessException("Session expired. Please login again.");
            }
        }

        response.EnsureSuccessStatusCode();
        
        var result = await response.Content.ReadFromJsonAsync<T>(_jsonOptions, cancellationToken);
        return result ?? throw new InvalidOperationException("Response deserialization returned null");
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
