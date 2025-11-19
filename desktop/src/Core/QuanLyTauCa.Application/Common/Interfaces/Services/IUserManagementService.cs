using QuanLyTauCa.Application.Common.Models;
using System.Threading;
using System.Threading.Tasks;

namespace QuanLyTauCa.Application.Common.Interfaces.Services
{
    public interface IUserManagementService
    {
        Task<ManagedUserListResponse> GetManagedUsersAsync(AdminUserQueryParameters query, CancellationToken cancellationToken);
        Task<ManagedUserResponse> CreateManagedUserAsync(CreateManagedUserRequest request, CancellationToken cancellationToken);
        Task<ManagedUserResponse> UpdateManagedUserAsync(string userId, UpdateManagedUserRequest request, CancellationToken cancellationToken);
        Task<ManagedUserPasswordResponse> ResetManagedUserPasswordAsync(string userId, CancellationToken cancellationToken);
        Task<ManagedUserResponse> UpdateManagedUserStatusAsync(string userId, UpdateManagedUserStatusRequest request, CancellationToken cancellationToken);
        Task DeleteManagedUserAsync(string userId, CancellationToken cancellationToken);
    }
}
