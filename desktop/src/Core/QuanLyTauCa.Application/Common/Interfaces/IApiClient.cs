namespace QuanLyTauCa.Application.Common.Interfaces;

/// <summary>
/// Interface cho HTTP API Client
/// Sử dụng để gọi các REST API của backend
/// Triển khai trong Infrastructure layer với Polly retry logic và auto-refresh token
/// </summary>
public interface IApiClient
{
    /// <summary>
    /// Đặt Access Token cho các request tiếp theo
    /// </summary>
    /// <param name="token">Access token</param>
    void SetAccessToken(string? token);

    /// <summary>
    /// Thực hiện GET request và deserialize response thành type T
    /// </summary>
    /// <typeparam name="T">Kiểu dữ liệu trả về</typeparam>
    /// <param name="endpoint">Endpoint API (ví dụ: "api/vessels")</param>
    /// <param name="cancellationToken">Token để hủy request</param>
    /// <returns>Dữ liệu đã deserialize</returns>
    Task<T> GetAsync<T>(string endpoint, CancellationToken cancellationToken = default);

    /// <summary>
    /// Thực hiện POST request với payload và deserialize response thành type T
    /// </summary>
    /// <typeparam name="T">Kiểu dữ liệu trả về</typeparam>
    /// <param name="endpoint">Endpoint API</param>
    /// <param name="data">Payload gửi đi</param>
    /// <param name="cancellationToken">Token để hủy request</param>
    /// <returns>Dữ liệu đã deserialize</returns>
    Task<T> PostAsync<T>(string endpoint, object data, CancellationToken cancellationToken = default);

    /// <summary>
    /// Thực hiện PUT request để cập nhật dữ liệu
    /// </summary>
    /// <typeparam name="T">Kiểu dữ liệu trả về</typeparam>
    /// <param name="endpoint">Endpoint API</param>
    /// <param name="data">Payload gửi đi</param>
    /// <param name="cancellationToken">Token để hủy request</param>
    /// <returns>Dữ liệu đã deserialize</returns>
    Task<T> PutAsync<T>(string endpoint, object data, CancellationToken cancellationToken = default);

    /// <summary>
    /// Thực hiện DELETE request
    /// </summary>
    /// <param name="endpoint">Endpoint API</param>
    /// <param name="cancellationToken">Token để hủy request</param>
    Task DeleteAsync(string endpoint, CancellationToken cancellationToken = default);
}
