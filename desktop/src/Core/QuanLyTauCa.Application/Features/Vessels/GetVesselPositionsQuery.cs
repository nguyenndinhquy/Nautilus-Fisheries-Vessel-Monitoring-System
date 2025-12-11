namespace QuanLyTauCa.Application.Features.Vessels;

/// <summary>
/// Query để lấy danh sách vị trí hiện tại của tất cả tàu
/// </summary>
public class GetVesselPositionsQuery
{
    /// <summary>
    /// Chỉ lấy các tàu đang hoạt động (Active)
    /// </summary>
    public bool ActiveOnly { get; set; } = true;

    /// <summary>
    /// Lọc theo trạng thái VMS (optional)
    /// Null = lấy tất cả
    /// </summary>
    public Domain.Enums.VmsDeviceStatus? StatusFilter { get; set; }
}
