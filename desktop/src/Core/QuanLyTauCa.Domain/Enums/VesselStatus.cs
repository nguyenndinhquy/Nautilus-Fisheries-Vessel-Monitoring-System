namespace QuanLyTauCa.Domain.Enums;

/// <summary>
/// Trạng thái của tàu cá
/// Đồng bộ với VesselStatus enum trong database (Prisma schema)
/// </summary>
public enum VesselStatus
{
    /// <summary>
    /// Tàu đang hoạt động bình thường
    /// </summary>
    Active,

    /// <summary>
    /// Tàu tạm ngưng hoạt động
    /// </summary>
    Inactive,

    /// <summary>
    /// Tàu đang bảo trì
    /// </summary>
    Maintenance,

    /// <summary>
    /// Tàu đã ngừng hoạt động vĩnh viễn
    /// </summary>
    Decommissioned
}
