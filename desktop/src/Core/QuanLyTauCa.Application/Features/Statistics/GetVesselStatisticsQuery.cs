using MediatR;

namespace QuanLyTauCa.Application.Features.Statistics;

/// <summary>
/// Query để lấy thống kê tàu cá
/// </summary>
public record GetVesselStatisticsQuery : IRequest<VesselStatisticsDto>;
