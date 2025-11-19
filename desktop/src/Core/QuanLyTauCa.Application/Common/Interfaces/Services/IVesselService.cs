using QuanLyTauCa.Application.DTOs;
using QuanLyTauCa.Application.Common.Models;
using System.Threading;
using System.Threading.Tasks;

namespace QuanLyTauCa.Application.Common.Interfaces.Services
{
    public interface IVesselService
    {
        Task<PaginatedResult<VesselDto>> GetVesselsAsync(int page, int pageSize, string sortBy, string sortOrder, CancellationToken cancellationToken);
        Task<bool> DeleteVesselAsync(string vesselId, CancellationToken cancellationToken);
        // Add other methods as needed, e.g., GetVesselById, CreateVessel, UpdateVessel
    }
}
