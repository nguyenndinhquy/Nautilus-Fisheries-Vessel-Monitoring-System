using System;

namespace QuanLyTauCa.Application.DTOs
{
    public class VesselStatisticsDto
    {
        public int TotalVessels { get; set; }
        public int ActiveVessels { get; set; }
        public int InactiveVessels { get; set; }
        public decimal AverageLengthMeters { get; set; }
        public decimal AverageGrossTonnage { get; set; }
        public DateTime LastUpdated { get; set; }
    }
}
