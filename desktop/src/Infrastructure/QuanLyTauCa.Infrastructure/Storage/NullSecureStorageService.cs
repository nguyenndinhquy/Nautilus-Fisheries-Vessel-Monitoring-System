using System.Threading.Tasks;
using QuanLyTauCa.Application.Common.Interfaces;

namespace QuanLyTauCa.Infrastructure.Storage;

/// <summary>
/// Fallback secure storage implementation that performs no persistence.
/// Useful for development environments where DPAPI is unavailable.
/// </summary>
public sealed class NullSecureStorageService : ISecureStorageService
{
    public Task SaveAsync(string key, string value) => Task.CompletedTask;

    public Task<string?> GetAsync(string key) => Task.FromResult<string?>(null);

    public Task RemoveAsync(string key) => Task.CompletedTask;

    public Task ClearAllAsync() => Task.CompletedTask;
}
