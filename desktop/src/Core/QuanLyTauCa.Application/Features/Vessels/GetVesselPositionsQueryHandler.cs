using QuanLyTauCa.Domain.Enums;

namespace QuanLyTauCa.Application.Features.Vessels;

/// <summary>
/// Handler xử lý query GetVesselPositions
/// Hiện tại sử dụng mock data để demo
/// TODO: Kết nối với backend API khi sẵn sàng
/// </summary>
public class GetVesselPositionsQueryHandler
{
    private static readonly Random _random = new();

    /// <summary>
    /// Xử lý query và trả về danh sách vị trí tàu
    /// </summary>
    public Task<List<VesselPositionDto>> Handle(GetVesselPositionsQuery query)
    {
        // Mock data - Vùng biển Việt Nam (từ Quảng Ninh đến Cà Mau)
        var mockData = GenerateMockVesselPositions();

        // Apply filters
        if (query.StatusFilter.HasValue)
        {
            mockData = mockData.Where(v => v.DeviceStatus == query.StatusFilter.Value).ToList();
        }

        return Task.FromResult(mockData);
    }

    /// <summary>
    /// Generate mock vessel positions
    /// </summary>
    private List<VesselPositionDto> GenerateMockVesselPositions()
    {
        var positions = new List<VesselPositionDto>();
        var provinces = new[]
        {
            ("QN", "Quảng Ninh", 20.95, 107.08),
            ("HP", "Hải Phòng", 20.46, 106.68),
            ("TH", "Thanh Hóa", 19.81, 105.78),
            ("NA", "Nghệ An", 18.68, 105.68),
            ("HT", "Hà Tĩnh", 18.34, 105.91),
            ("QB", "Quảng Bình", 17.47, 106.62),
            ("QT", "Quảng Trị", 16.74, 107.19),
            ("TT", "Thừa Thiên Huế", 16.46, 107.59),
            ("DN", "Đà Nẵng", 16.05, 108.22),
            ("QN2", "Quảng Nam", 15.57, 108.48),
            ("QNg", "Quảng Ngãi", 15.12, 108.80),
            ("BD", "Bình Định", 13.77, 109.22),
            ("PY", "Phú Yên", 13.09, 109.31),
            ("KH", "Khánh Hòa", 12.25, 109.19),
            ("NT", "Ninh Thuận", 11.67, 109.01),
            ("BT", "Bình Thuận", 10.93, 108.10),
            ("VT", "Vũng Tàu", 10.35, 107.08),
            ("BRV", "Bà Rịa", 10.51, 107.16),
            ("CM", "Cà Mau", 9.18, 105.15)
        };

        var vesselTypes = new[] { "Tàu cá", "Tàu lưới kéo", "Tàu câu", "Tàu vó" };
        var ownerNames = new[] { "Nguyễn Văn A", "Trần Văn B", "Lê Thị C", "Phạm Văn D", "Hoàng Thị E" };

        for (int i = 1; i <= 15; i++)
        {
            var province = provinces[_random.Next(provinces.Length)];
            var vesselCode = $"{province.Item1}-{10000 + i:D5}";
            
            // Random offset from province center (±0.5 degrees)
            var lat = province.Item3 + (_random.NextDouble() - 0.5) * 1.0;
            var lng = province.Item4 + (_random.NextDouble() - 0.5) * 1.0;

            var status = (VmsDeviceStatus)_random.Next(0, 4);

            positions.Add(new VesselPositionDto
            {
                VesselId = Guid.NewGuid().ToString(),
                VesselCode = vesselCode,
                VesselName = $"Tàu {province.Item2} {i}",
                VesselType = vesselTypes[_random.Next(vesselTypes.Length)],
                Latitude = lat,
                Longitude = lng,
                SpeedKnots = status == VmsDeviceStatus.Online ? _random.Next(5, 20) : _random.Next(0, 5),
                HeadingDegrees = _random.Next(0, 360),
                DeviceStatus = status,
                Timestamp = DateTime.UtcNow.AddMinutes(-_random.Next(0, 30)),
                OwnerName = ownerNames[_random.Next(ownerNames.Length)]
            });
        }

        return positions;
    }
}
