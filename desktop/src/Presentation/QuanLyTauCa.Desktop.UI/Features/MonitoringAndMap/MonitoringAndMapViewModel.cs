using System;
using System.Collections.ObjectModel;
using System.Timers;
using System.Threading.Tasks;
using System.Linq;
using System.Collections.Generic;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using QuanLyTauCa.Application.Features.Vessels;
using QuanLyTauCa.Desktop.UI.Features.MonitoringAndMap.Models;
using Mapsui;
using Mapsui.Layers;
using Mapsui.Nts;
using Mapsui.Projections;
using Mapsui.Styles;
using Mapsui.Tiling;
using Mapsui.UI;
using Mapsui.Providers;
using NetTopologySuite.Geometries;
using QuanLyTauCa.Domain.Enums;

namespace QuanLyTauCa.Desktop.UI.Features.MonitoringAndMap
{
    public partial class MonitoringAndMapViewModel : ObservableObject
    {
        private readonly GetVesselPositionsQueryHandler _queryHandler;
        private readonly System.Timers.Timer _refreshTimer;

        [ObservableProperty]
        private Map? _map;

        [ObservableProperty]
        private ObservableCollection<VesselMarkerModel> _vessels = new();

        [ObservableProperty]
        private VesselMarkerModel? _selectedVessel;

        [ObservableProperty]
        private int _onlineCount;

        [ObservableProperty]
        private int _offlineCount;

        [ObservableProperty]
        private int _totalCount;

        [ObservableProperty]
        private bool _isLoading;

        [ObservableProperty]
        private string _searchText = string.Empty;

        public MonitoringAndMapViewModel()
        {
            _queryHandler = new GetVesselPositionsQueryHandler();
            
            // Setup auto-refresh timer (30 seconds)
            _refreshTimer = new System.Timers.Timer(30000);
            _refreshTimer.Elapsed += OnRefreshTimerElapsed;
            _refreshTimer.AutoReset = true;

            // Initialize map FIRST
            Console.WriteLine("Initializing map...");
            InitializeMap();
            
            // Then load vessels
            Console.WriteLine("Loading vessels...");
            _ = LoadVesselsAsync();
            
            // Start timer
            _refreshTimer.Start();
            Console.WriteLine("MonitoringAndMapViewModel initialized successfully");
        }

        /// <summary>
        /// Initialize Mapsui map
        /// </summary>
        private void InitializeMap()
        {
            try
            {
                Console.WriteLine("Creating new Map instance...");
                Map = new Map
                {
                    CRS = "EPSG:3857", // Web Mercator projection
                };

                Console.WriteLine("Adding OpenStreetMap layer...");
                // Add OpenStreetMap layer
                Map.Layers.Add(OpenStreetMap.CreateTileLayer());

                // Set initial view to Kien Giang - Ca Mau area (Southwest Vietnam)
                // Bounding box: Lat 8.5-10.0, Lon 104.0-105.5
                var centerLat = 9.25; // Center of Kien Giang - Ca Mau
                var centerLng = 104.75;
                var (centerX, centerY) = SphericalMercator.FromLonLat(centerLng, centerLat);
                
                Console.WriteLine($"Centering map at: Lat={centerLat}, Lon={centerLng}");
                Map.Navigator.CenterOnAndZoomTo(
                    new Mapsui.MPoint(centerX, centerY),
                    Map.Navigator.Resolutions[8] // Zoom level 8 for better detail
                );
                
                Console.WriteLine("Map initialized successfully!");
            }
            catch (Exception ex)
            {
                Console.WriteLine($"ERROR initializing map: {ex.Message}");
                Console.WriteLine($"Stack trace: {ex.StackTrace}");
            }
        }

        /// <summary>
        /// Load vessel positions
        /// </summary>
        private async Task LoadVesselsAsync()
        {
            IsLoading = true;
            try
            {
                Console.WriteLine("LoadVesselsAsync started...");
                // TODO: Replace with real API call
                // For now, use mock data in Kien Giang - Ca Mau area
                await Task.Delay(500); // Simulate API delay

                var mockVessels = GenerateMockVessels();
                Console.WriteLine($"Generated {mockVessels.Count} mock vessels");
                
                Vessels.Clear();
                foreach (var vessel in mockVessels)
                {
                    Vessels.Add(vessel);
                }

                // Update statistics
                TotalCount = Vessels.Count;
                OnlineCount = Vessels.Count(v => v.DeviceStatus == VmsDeviceStatus.Online);
                OfflineCount = Vessels.Count(v => v.DeviceStatus == VmsDeviceStatus.Offline);

                Console.WriteLine($"Stats - Total: {TotalCount}, Online: {OnlineCount}, Offline: {OfflineCount}");

                // Update map markers
                Console.WriteLine("Updating map markers...");
                UpdateMapMarkers();
                Console.WriteLine("Map markers updated successfully");
            }
            catch (Exception ex)
            {
                Console.WriteLine($"ERROR loading vessels: {ex.Message}");
                Console.WriteLine($"Stack trace: {ex.StackTrace}");
            }
            finally
            {
                IsLoading = false;
            }
        }

        /// <summary>
        /// Generate mock vessel data in Kien Giang - Ca Mau area
        /// </summary>
        private List<VesselMarkerModel> GenerateMockVessels()
        {
            var random = new Random();
            var vessels = new List<VesselMarkerModel>();

            // Kien Giang - Ca Mau bounding box
            const double latMin = 8.5;
            const double latMax = 10.0;
            const double lonMin = 104.0;
            const double lonMax = 105.5;

            // Generate 15 mock vessels
            for (int i = 0; i < 15; i++)
            {
                var lat = latMin + (random.NextDouble() * (latMax - latMin));
                var lon = lonMin + (random.NextDouble() * (lonMax - lonMin));
                var isOnline = random.Next(100) > 20; // 80% online, 20% offline

                vessels.Add(new VesselMarkerModel
                {
                    VesselId = $"VSL{i + 1:D3}",
                    VesselCode = $"KG-{random.Next(1000, 9999)}",
                    VesselName = $"Tàu {GetVietnameseVesselName(i)}",
                    Latitude = lat,
                    Longitude = lon,
                    SpeedKnots = (decimal)(random.Next(0, 20) + random.NextDouble()),
                    HeadingDegrees = random.Next(0, 360),
                    DeviceStatus = isOnline ? VmsDeviceStatus.Online : VmsDeviceStatus.Offline,
                    Timestamp = DateTime.Now.AddMinutes(-random.Next(0, 30)),
                    MarkerColor = isOnline ? "#059669" : "#DC2626" // Green or Red
                });
            }

            return vessels;
        }

        /// <summary>
        /// Get Vietnamese vessel names
        /// </summary>
        private string GetVietnameseVesselName(int index)
        {
            var names = new[] {
                "Thành Công", "Phát Tài", "Hải Long", "Thanh Bình",
                "An Phát", "Hoàng Gia", "Đại Dương", "Minh Phát",
                "Tân Phát", "Hòa Bình", "Thịnh Vượng", "Phú Quý",
                "Long An", "Bình An", "Tài Lộc"
            };
            return index < names.Length ? names[index] : $"Số {index + 1}";
        }

        /// <summary>
        /// Update markers on map
        /// </summary>
        private void UpdateMapMarkers()
        {
            if (Map == null) return;

            // Remove existing vessel layer
            var existingLayer = Map.Layers.FirstOrDefault(l => l.Name == "Vessels");
            if (existingLayer != null)
            {
                Map.Layers.Remove(existingLayer);
            }

            // Create new vessel layer
            var vesselFeatures = new List<IFeature>();

            foreach (var vessel in Vessels)
            {
                var (x, y) = SphericalMercator.FromLonLat(vessel.Longitude, vessel.Latitude);
                var point = new Point(x, y);
                
                var feature = new GeometryFeature
                {
                    Geometry = point,
                    ["VesselId"] = vessel.VesselId,
                    ["VesselCode"] = vessel.VesselCode,
                    ["VesselName"] = vessel.VesselName ?? "N/A",
                    ["DeviceStatus"] = vessel.DeviceStatus.ToString()
                };


                // Style based on status
                var color = HexToMapsuiColor(vessel.MarkerColor);
                feature.Styles.Add(new SymbolStyle
                {
                    SymbolScale = 0.8,
                    SymbolType = SymbolType.Ellipse,
                    Fill = new Brush(color),
                    Outline = new Pen(Mapsui.Styles.Color.White, 2)
                });

                vesselFeatures.Add(feature);
            }

            var vesselLayer = new MemoryLayer
            {
                Name = "Vessels",
                Features = vesselFeatures
            };

            Map.Layers.Add(vesselLayer);
            Map.RefreshData();
        }

        /// <summary>
        /// Helper method to convert HEX color to Mapsui Color
        /// </summary>
        private static Mapsui.Styles.Color HexToMapsuiColor(string hex)
        {
            hex = hex.TrimStart('#');
            
            byte r = Convert.ToByte(hex.Substring(0, 2), 16);
            byte g = Convert.ToByte(hex.Substring(2, 2), 16);
            byte b = Convert.ToByte(hex.Substring(4, 2), 16);
            
            return new Mapsui.Styles.Color(r, g, b);
        }


        /// <summary>
        /// Handle map click to select vessel
        /// </summary>
        public void OnMapClicked(MapInfo? mapInfo)
        {
            if (mapInfo?.Feature == null) return;

            var vesselId = mapInfo.Feature["VesselId"]?.ToString();
            if (string.IsNullOrEmpty(vesselId)) return;

            var vessel = Vessels.FirstOrDefault(v => v.VesselId == vesselId);
            if (vessel != null)
            {
                SelectVessel(vessel);
            }
        }

        /// <summary>
        /// Select a vessel
        /// </summary>
        [RelayCommand]
        private void SelectVessel(VesselMarkerModel vessel)
        {
            // Deselect previous
            if (SelectedVessel != null)
            {
                SelectedVessel.IsSelected = false;
            }

            // Select new
            vessel.IsSelected = true;
            SelectedVessel = vessel;

            // Center map on vessel
            if (Map != null)
            {
                var (x, y) = SphericalMercator.FromLonLat(vessel.Longitude, vessel.Latitude);
                Map.Navigator.CenterOnAndZoomTo(new Mapsui.MPoint(x, y), Map.Navigator.Resolutions[8]);
            }
        }

        /// <summary>
        /// Refresh vessel positions manually
        /// </summary>
        [RelayCommand]
        private async Task Refresh()
        {
            await LoadVesselsAsync();
        }

        /// <summary>
        /// Auto-refresh timer handler
        /// </summary>
        private async void OnRefreshTimerElapsed(object? sender, ElapsedEventArgs e)
        {
            await LoadVesselsAsync();
        }

        /// <summary>
        /// Search vessels
        /// </summary>
        partial void OnSearchTextChanged(string value)
        {
            // TODO: Implement filtering
        }

        /// <summary>
        /// Cleanup
        /// </summary>
        ~MonitoringAndMapViewModel()
        {
            _refreshTimer?.Stop();
            _refreshTimer?.Dispose();
        }
    }
}
