using System;

namespace QuanLyTauCa.Desktop.UI.Models;

/// <summary>
/// Model representing a crew member assigned to a trip
/// </summary>
public class CrewMemberModel
{
    public string Id { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string Role { get; set; } = string.Empty;
    public DateTime JoinDate { get; set; }
    public DateTime? LeaveDate { get; set; }
    public string? Phone { get; set; }
    public string? CitizenId { get; set; }
}
