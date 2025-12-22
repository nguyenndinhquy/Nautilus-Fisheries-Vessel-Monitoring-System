using QuanLyTauCa.Application.DTOs;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;

namespace QuanLyTauCa.Application.Common.Interfaces.Services
{
    /// <summary>
    /// Service interface for User management operations
    /// </summary>
    public interface IUserService
    {
        /// <summary>
        /// Get all users with fleet_owner role for dropdown selection
        /// </summary>
        /// <returns>List of users with fleet_owner role</returns>
        Task<IEnumerable<UserDto>> GetFleetOwnersAsync(CancellationToken cancellationToken = default);
    }
}
