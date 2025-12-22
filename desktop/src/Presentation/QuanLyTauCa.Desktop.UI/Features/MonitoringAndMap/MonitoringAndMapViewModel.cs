using System;
using System.Collections.ObjectModel;
using System.Timers;
using System.Threading.Tasks;
using System.Linq;
using System.Collections.Generic;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using QuanLyTauCa.Application.Common.Interfaces;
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

        [ObservableProperty]
        private DateTime _lastUpdateTime = DateTime.Now;

        public MonitoringAndMapViewModel(IApiClient apiClient)
        {
            // Initialize query handler with API client
            _queryHandler = new GetVesselPositionsQueryHandler(apiClient);
            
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
        /// Initialize Mapsui map centered on Hà Tiên, Kiên Giang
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

                // Set initial view to Hà Tiên, Kiên Giang area
                // Hà Tiên coordinates: 10.383°N, 104.483°E
                // Coverage area: Hà Tiên - Phú Quốc - Gulf of Thailand
                var centerLat = 10.383;  // Hà Tiên city center
                var centerLng = 104.483; // Hà Tiên longitude
                var (centerX, centerY) = SphericalMercator.FromLonLat(centerLng, centerLat);
                
                Console.WriteLine($"Centering map at Hà Tiên: Lat={centerLat}, Lon={centerLng}");
                Map.Navigator.CenterOnAndZoomTo(
                    new Mapsui.MPoint(centerX, centerY),
                    Map.Navigator.Resolutions[9] // Zoom level 9 for coastal fishing area
                );
                
                Console.WriteLine("Map initialized successfully at Hà Tiên, Kiên Giang!");
            }
            catch (Exception ex)
            {
                Console.WriteLine($"ERROR initializing map: {ex.Message}");
                Console.WriteLine($"Stack trace: {ex.StackTrace}");
            }
        }

        /// <summary>
        /// Load vessel positions from backend API
        /// </summary>
        private async Task LoadVesselsAsync()
        {
            IsLoading = true;
            try
            {
                Console.WriteLine("LoadVesselsAsync started - calling backend API...");
                
                // Call real backend API through query handler
                var query = new GetVesselPositionsQuery();
                var vesselPositions = await _queryHandler.Handle(query);
                
                Console.WriteLine($"Received {vesselPositions.Count} vessel positions from API");
                
                Vessels.Clear();
                foreach (var position in vesselPositions)
                {
                    // Determine marker color based on device status
                    var markerColor = position.DeviceStatus switch
                    {
                        VmsDeviceStatus.Online => "#059669", // Green
                        VmsDeviceStatus.Offline => "#DC2626", // Red
                        VmsDeviceStatus.LostGPS => "#EAB308", // Yellow
                        VmsDeviceStatus.LowBattery => "#F97316", // Orange
                        _ => "#6B7280" // Gray
                    };

                    Vessels.Add(new VesselMarkerModel
                    {
                        VesselId = position.VesselId,
                        VesselCode = position.VesselCode,
                        VesselName = position.VesselName ?? "N/A",
                        Latitude = position.Latitude,
                        Longitude = position.Longitude,
                        SpeedKnots = position.SpeedKnots ?? 0,
                        HeadingDegrees = position.HeadingDegrees ?? 0,
                        DeviceStatus = position.DeviceStatus,
                        Timestamp = position.Timestamp,
                        MarkerColor = markerColor
                    });
                }

                // Update statistics
                TotalCount = Vessels.Count;
                OnlineCount = Vessels.Count(v => v.DeviceStatus == VmsDeviceStatus.Online);
                OfflineCount = Vessels.Count(v => v.DeviceStatus == VmsDeviceStatus.Offline);
                LastUpdateTime = DateTime.Now;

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
