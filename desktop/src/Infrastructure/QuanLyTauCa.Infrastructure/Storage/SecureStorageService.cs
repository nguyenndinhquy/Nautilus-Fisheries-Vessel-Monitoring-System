using System.Runtime.Versioning;
using System.Security.Cryptography;
using System.Text;
using QuanLyTauCa.Application.Common.Interfaces;

namespace QuanLyTauCa.Infrastructure.Storage;

/// <summary>
/// Triển khai ISecureStorageService sử dụng Windows DPAPI (Data Protection API)
/// Lưu trữ dữ liệu nhạy cảm (như Refresh Token) được mã hóa
/// </summary>
[SupportedOSPlatform("windows")]
public class SecureStorageService : ISecureStorageService
{
    private readonly string _storagePath;
    private readonly ILoggingService _logger;

    public SecureStorageService(ILoggingService logger)
    {
        _logger = logger;
        
        // Tạo thư mục lưu trữ trong AppData/Local
        var appDataPath = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
        _storagePath = Path.Combine(appDataPath, "FVMMS", "SecureStorage");
        
        if (!Directory.Exists(_storagePath))
        {
            Directory.CreateDirectory(_storagePath);
            _logger.LogInformation("Created secure storage directory: {Path}", _storagePath);
        }
    }

    public async Task SaveAsync(string key, string value)
    {
        try
        {
            // Mã hóa dữ liệu sử dụng DPAPI (chỉ hoạt động trên Windows)
            var plainBytes = Encoding.UTF8.GetBytes(value);
            var encryptedBytes = ProtectedData.Protect(
                plainBytes,
                optionalEntropy: null,
                scope: DataProtectionScope.CurrentUser
            );

            // Lưu vào file
            var filePath = GetFilePath(key);
            await File.WriteAllBytesAsync(filePath, encryptedBytes);
            
            _logger.LogDebug("Saved encrypted data for key: {Key}", key);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to save secure data for key: {Key}", key);
            throw;
        }
    }

    public async Task<string?> GetAsync(string key)
    {
        try
        {
            var filePath = GetFilePath(key);
            
            if (!File.Exists(filePath))
            {
                _logger.LogDebug("No secure data found for key: {Key}", key);
                return null;
            }

            // Đọc và giải mã dữ liệu
            var encryptedBytes = await File.ReadAllBytesAsync(filePath);
            var plainBytes = ProtectedData.Unprotect(
                encryptedBytes,
                optionalEntropy: null,
                scope: DataProtectionScope.CurrentUser
            );

            var value = Encoding.UTF8.GetString(plainBytes);
            _logger.LogDebug("Retrieved encrypted data for key: {Key}", key);
            
            return value;
        }
        catch (CryptographicException ex)
        {
            _logger.LogError(ex, "Failed to decrypt data for key: {Key}", key);
            return null;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to get secure data for key: {Key}", key);
            throw;
        }
    }

    public async Task RemoveAsync(string key)
    {
        try
        {
            var filePath = GetFilePath(key);
            
            if (File.Exists(filePath))
            {
                await Task.Run(() => File.Delete(filePath));
                _logger.LogDebug("Removed secure data for key: {Key}", key);
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to remove secure data for key: {Key}", key);
            throw;
        }
    }

    public async Task ClearAllAsync()
    {
        try
        {
            if (Directory.Exists(_storagePath))
            {
                await Task.Run(() => Directory.Delete(_storagePath, recursive: true));
                Directory.CreateDirectory(_storagePath);
                _logger.LogInformation("Cleared all secure storage data");
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to clear secure storage");
            throw;
        }
    }

    private string GetFilePath(string key)
    {
        // Sanitize key để tránh path traversal
        var sanitizedKey = string.Join("_", key.Split(Path.GetInvalidFileNameChars()));
        return Path.Combine(_storagePath, $"{sanitizedKey}.dat");
    }
}
