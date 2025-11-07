using MediatR;
using QuanLyTauCa.Application.Common.Models;

namespace QuanLyTauCa.Application.Features.Vessels;

/// <summary>
/// Query để lấy danh sách tàu cá với pagination
/// Sử dụng MediatR CQRS pattern
/// </summary>
public class GetVesselListQuery : IRequest<PaginatedResult<VesselDto>>
{
    public int Page { get; init; } = 1;
    public int PageSize { get; init; } = 10;
    public string? SortBy { get; init; } = "createdAt";
    public string? SortOrder { get; init; } = "desc";
}
