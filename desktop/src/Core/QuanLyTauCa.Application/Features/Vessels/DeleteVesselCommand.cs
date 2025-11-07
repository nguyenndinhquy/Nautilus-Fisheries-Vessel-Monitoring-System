using MediatR;

namespace QuanLyTauCa.Application.Features.Vessels;

/// <summary>
/// Command để xóa tàu cá (soft delete)
/// </summary>
public class DeleteVesselCommand : IRequest<bool>
{
    public string VesselId { get; init; } = string.Empty;
}
