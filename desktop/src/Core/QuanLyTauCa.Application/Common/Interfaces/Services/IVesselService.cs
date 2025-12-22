using QuanLyTauCa.Application.DTOs;
using QuanLyTauCa.Application.Common.Models;
using System.Threading;
using System.Threading.Tasks;

namespace QuanLyTauCa.Application.Common.Interfaces.Services
{
    public interface IVesselService
    {
        Task<PaginatedResult<VesselDto>> GetVesselsAsync(int page, int pageSize, string sortBy, string sortOrder, string? searchTerm, CancellationToken cancellationToken);
        Task<VesselDto> GetVesselByIdAsync(string vesselId, CancellationToken cancellationToken);
        Task<VesselDto> CreateVesselAsync(CreateVesselRequest request, CancellationToken cancellationToken);
        Task<VesselDto> UpdateVesselAsync(string vesselId, UpdateVesselRequest request, CancellationToken cancellationToken);
        Task<bool> DeleteVesselAsync(string vesselId, CancellationToken cancellationToken);
    }
}
