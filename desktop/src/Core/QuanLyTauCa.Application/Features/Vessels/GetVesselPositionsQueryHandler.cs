using NetTopologySuite.IO;
using NetTopologySuite.Geometries;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Domain.Enums;

namespace QuanLyTauCa.Application.Features.Vessels;

/// <summary>
/// Handler xử lý query GetVesselPositions
/// Kết nối với backend API để lấy vị trí tàu và parse WKT geometry
/// </summary>
public class GetVesselPositionsQueryHandler
{
    private readonly IApiClient _apiClient;
    private readonly WKTReader _wktReader;

    public GetVesselPositionsQueryHandler(IApiClient apiClient)
    {
        _apiClient = apiClient;
        _wktReader = new WKTReader();
    }

    /// <summary>
    /// Xử lý query và trả về danh sách vị trí tàu từ API
    /// </summary>
    public async Task<List<VesselPositionDto>> Handle(GetVesselPositionsQuery query)
    {
        try
        {
            // Call backend API to get all vessels tracking data
            var apiResponse = await _apiClient.GetAllVesselsTrackingAsync<VesselTrackingApiResponse>();

            if (apiResponse?.Data == null)
            {
                return new List<VesselPositionDto>();
            }

            // Convert API DTOs to domain DTOs with WKT parsing
            var positions = new List<VesselPositionDto>();

            foreach (var apiDto in apiResponse.Data)
            {
                try
                {
                    // Parse WKT geometry if available ("POINT(lon lat)")
                    double latitude = (double)apiDto.Latitude;
                    double longitude = (double)apiDto.Longitude;

                    if (!string.IsNullOrEmpty(apiDto.Geom))
                    {
                        var geometry = _wktReader.Read(apiDto.Geom);
                        if (geometry is Point point)
                        {
                            // WKT format is "POINT(X Y)" where X=longitude, Y=latitude
                            longitude = point.X;
                            latitude = point.Y;
                        }
                    }

                    // Map device status string to enum
                    var deviceStatus = apiDto.DeviceStatus.ToLowerInvariant() switch
                    {
                        "online" => VmsDeviceStatus.Online,
                        "offline" => VmsDeviceStatus.Offline,
                        "lost_gps" => VmsDeviceStatus.LostGPS,
                        "low_battery" => VmsDeviceStatus.LowBattery,
                        _ => VmsDeviceStatus.Offline
                    };

                    // Apply status filter if specified
                    if (query.StatusFilter.HasValue && deviceStatus != query.StatusFilter.Value)
                    {
                        continue;
                    }

                    positions.Add(new VesselPositionDto
                    {
                        VesselId = apiDto.VesselId,
                        VesselCode = apiDto.Vessel?.VesselCode ?? "N/A",
                        VesselName = apiDto.Vessel?.VesselName,
                        VesselType = apiDto.Vessel?.VesselType,
                        Latitude = latitude,
                        Longitude = longitude,
                        TripId = apiDto.TripId,
                        GpsAccuracyMeters = apiDto.GpsAccuracyMeters,
                        SpeedKnots = apiDto.SpeedKnots,
                        HeadingDegrees = apiDto.HeadingDegrees,
                        SignalQuality = apiDto.SignalQuality,
                        DeviceStatus = deviceStatus,
                        Timestamp = apiDto.Timestamp
                    });
                }
                catch (Exception ex)
                {
                    // Log WKT parsing error but continue processing other vessels
                    Console.WriteLine($"Error parsing vessel position {apiDto.VesselId}: {ex.Message}");
                }
            }

            return positions;
        }
        catch (Exception ex)
        {
            // Log API error
            Console.WriteLine($"Error fetching vessel positions from API: {ex.Message}");
            
            // Return empty list on API failure
            return new List<VesselPositionDto>();
        }
    }
}
