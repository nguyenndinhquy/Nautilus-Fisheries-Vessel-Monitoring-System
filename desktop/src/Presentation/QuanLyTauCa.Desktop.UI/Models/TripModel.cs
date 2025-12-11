using System;
using CommunityToolkit.Mvvm.ComponentModel;

namespace QuanLyTauCa.Desktop.UI.Models
{
    public partial class TripModel : ObservableObject
    {
        public string Id { get; set; } = string.Empty;
        public string TripCode { get; set; } = string.Empty; // Mã chuyến đi (VD: TR-2024-001)
        public string VesselName { get; set; } = string.Empty;
        public string VesselNumber { get; set; } = string.Empty;
        public string CaptainName { get; set; } = string.Empty;
        public DateTime DepartureDate { get; set; }
        public DateTime? ReturnDate { get; set; } // Null nếu chưa về
        public DateTime ExpectedReturnDate { get; set; }
        public string DeparturePort { get; set; } = string.Empty;
        public string ArrivalPort { get; set; } = string.Empty;
        
        // Status: "Pending" (Chờ xuất bến), "OnSea" (Đang biển), "Completed" (Đã về), "Rejected" (Từ chối)
        [ObservableProperty]
        private string _status = "Pending";

        public int CrewCount { get; set; }
        public decimal TotalCatch { get; set; } // Tổng sản lượng (kg)
    }

    public class CatchLogModel
    {
        public string Id { get; set; } = string.Empty;
        public DateTime Timestamp { get; set; }
        public double Latitude { get; set; }
        public double Longitude { get; set; }
        public string Species { get; set; } = string.Empty; // Loài (Cá ngừ, Mực...)
        public decimal WeightKg { get; set; }
        public string Note { get; set; } = string.Empty;
    }
}
