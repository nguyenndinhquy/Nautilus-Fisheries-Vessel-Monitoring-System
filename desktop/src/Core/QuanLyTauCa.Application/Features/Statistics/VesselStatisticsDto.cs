namespace QuanLyTauCa.Application.Features.Statistics;

/// <summary>
/// Data Transfer Object cho thống kê tàu cá
/// </summary>
public class VesselStatisticsDto
{
    /// <summary>
    /// Tổng số tàu cá
    /// </summary>
    public int TotalVessels { get; init; }

    /// <summary>
    /// Số tàu đang hoạt động
    /// </summary>
    public int ActiveVessels { get; init; }

    /// <summary>
    /// Số tàu tạm ngưng
    /// </summary>
    public int InactiveVessels { get; init; }

    /// <summary>
    /// Số tàu đang bảo trì
    /// </summary>
    public int MaintenanceVessels { get; init; }

    /// <summary>
    /// Số tàu ngừng hoạt động vĩnh viễn
    /// </summary>
    public int DecommissionedVessels { get; init; }
}
