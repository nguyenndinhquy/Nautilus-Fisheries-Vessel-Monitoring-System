namespace QuanLyTauCa.Domain.Enums;

/// <summary>
/// Trạng thái thiết bị VMS (Vessel Monitoring System)
/// </summary>
public enum VmsDeviceStatus
{
    /// <summary>
    /// Thiết bị đang hoạt động và truyền tín hiệu bình thường
    /// </summary>
    Online = 0,

    /// <summary>
    /// Thiết bị mất kết nối hoặc tắt nguồn
    /// </summary>
    Offline = 1,

    /// <summary>
    /// Thiết bị hoạt động nhưng mất tín hiệu GPS
    /// </summary>
    LostGPS = 2,

    /// <summary>
    /// Pin thiết bị yếu, cần sạc hoặc thay thế
    /// </summary>
    LowBattery = 3
}
