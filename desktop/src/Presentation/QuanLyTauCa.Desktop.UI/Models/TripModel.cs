using System;

namespace QuanLyTauCa.Desktop.UI.Models
{
    /// <summary>
    /// Simple POCO for DataGrid binding - no ObservableObject needed for read-only display
    /// </summary>
    public class TripModel
    {
        public string Id { get; set; } = string.Empty;
        public string TripCode { get; set; } = string.Empty; // Mã chuyến đi (VD: TR-2024-001)
        public string VesselName { get; set; } = string.Empty;
        public string VesselNumber { get; set; } = string.Empty;
        public string VesselId { get; set; } = string.Empty; // Vessel ID for loading documents
        public string CaptainName { get; set; } = string.Empty;
        public DateTime DepartureDate { get; set; }
        public DateTime? ReturnDate { get; set; } // Null nếu chưa về
        public DateTime ExpectedReturnDate { get; set; }
        public string DeparturePort { get; set; } = string.Empty;
        public string ArrivalPort { get; set; } = string.Empty;
        
        // Trip Status: "planned", "awaiting_approval", "approved", "in_progress", "returning", "completed", "cancelled"
        public string Status { get; set; } = "planned";

        // Approval Status: "pending", "approved", "rejected" (null if not submitted)
        public string? ApprovalStatus { get; set; }

        // Approval/Rejection details
        public string? RejectionReason { get; set; }
        public string? ApprovalNotes { get; set; }
        public string? ApprovedBy { get; set; }
        public string? RejectedBy { get; set; }
        public DateTime? ApprovedAt { get; set; }
        public DateTime? RejectedAt { get; set; }

        public int CrewCount { get; set; }
        public decimal TotalCatch { get; set; } // Tổng sản lượng (kg)
        
        // UI Helper Properties
        public bool CanSubmitForApproval => Status == "planned" && ApprovalStatus != "pending";
        public bool CanApprove => ApprovalStatus == "pending";
        public bool CanReject => ApprovalStatus == "pending";
    }

    /// <summary>
    /// Fishing Log Model - Nhật ký khai thác (Read-only after sync)
    /// Maps to backend FishingLog table
    /// </summary>
    public class FishingLogModel
    {
        public string Id { get; set; } = string.Empty;
        public string TripId { get; set; } = string.Empty;
        public DateTime LogTime { get; set; } // Renamed from Timestamp for clarity
        public double Latitude { get; set; }
        public double Longitude { get; set; }
        public string SpeciesCode { get; set; } = string.Empty; // "TUN", "MAC", "SQD", "OTH"
        public decimal CatchWeightKg { get; set; }
        public string? FishingMethod { get; set; }
        public string? Notes { get; set; }
        public int? DepthMeters { get; set; }
        public decimal? WaterTemperatureC { get; set; }
        public string? PhotoUrl { get; set; } // Photo URL from backend
        public DateTime CreatedAt { get; set; }
        
        // UI Helper - Display species name from code
        public string SpeciesDisplayName => GetSpeciesName(SpeciesCode);
        
        private static string GetSpeciesName(string code)
        {
            return code switch
            {
                "TUN" => "Cá ngừ",
                "MAC" => "Cá thu",
                "SQD" => "Mực ống",
                "SHR" => "Tôm",
                "SNP" => "Cá hồng",
                "OTH" => "Loài khác",
                _ => code
            };
        }
    }
    
    /// <summary>
    /// Backward compatibility alias
    /// </summary>
    public class CatchLogModel : FishingLogModel
    {
        // Alias for backward compatibility with existing UI code
        public DateTime Timestamp
        {
            get => LogTime;
            set => LogTime = value;
        }
        
        public string Species
        {
            get => SpeciesDisplayName;
            set { } // Ignored setter for backward compatibility
        }
        
        public decimal WeightKg
        {
            get => CatchWeightKg;
            set => CatchWeightKg = value;
        }
        
        public string Note
        {
            get => Notes ?? string.Empty;
            set => Notes = value;
        }
    }
}
