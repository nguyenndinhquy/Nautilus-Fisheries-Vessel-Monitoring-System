using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using LiveChartsCore;
using LiveChartsCore.SkiaSharpView;
using LiveChartsCore.SkiaSharpView.Painting;
using SkiaSharp;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Interfaces.Services;
using QuanLyTauCa.Application.Common.Models;
using QuanLyTauCa.Application.DTOs;
using Microsoft.Extensions.Logging;

namespace QuanLyTauCa.Desktop.UI.Features.ReportsAndStatistics
{
    // Response DTOs matching backend structure (GET /api/dashboard)
    public class DashboardStatsResponse
    {
        public string VesselId { get; set; } = string.Empty;
        public string VesselName { get; set; } = string.Empty;
        public string VesselStatus { get; set; } = string.Empty;
        public StatsGroup Stats { get; set; } = new();
        public OperationalStateGroup OperationalState { get; set; } = new();
        public CurrentTripInfo? CurrentTrip { get; set; }
    }

    public class StatsGroup
    {
        public int TotalTrips { get; set; }
        public decimal TotalCatchWeightKg { get; set; }
        public int PendingNotifications { get; set; }
        public int ExpiringDocuments { get; set; }
    }

    public class OperationalStateGroup
    {
        public bool IsCompliant { get; set; }
        public DateTime? LastSyncTime { get; set; }
        public string? ActiveTripId { get; set; }
    }

    public class CurrentTripInfo
    {
        public string Id { get; set; } = string.Empty;
        public string TripCode { get; set; } = string.Empty;
        public string? DeparturePort { get; set; }
        public DateTime DepartureTime { get; set; }
        public DateTime? ExpectedReturnTime { get; set; }
        public string TripStatus { get; set; } = string.Empty;
        public string ApprovalStatus { get; set; } = string.Empty;
    }

    public class ViolationStatsResponse
    {
        public int Total { get; set; }
        public int Unresolved { get; set; }
        // Recent violations list not needed for dashboard KPIs
    }

    public class CatchBySpeciesDto
    {
        public string Name { get; set; } = string.Empty;
        public double Value { get; set; }
    }

    public partial class ReportsAndStatisticsViewModel : ObservableObject
    {
        private readonly IApiClient _apiClient;
        private readonly IVesselService _vesselService;
        private readonly ILogger<ReportsAndStatisticsViewModel> _logger;

        [ObservableProperty]
        private ObservableCollection<VesselDto> _vessels = new();

        [ObservableProperty]
        private VesselDto? _selectedVessel;

        [ObservableProperty]
        private int _totalTrips;

        [ObservableProperty]
        private string _totalCatch = "0 kg";

        [ObservableProperty]
        private int _violations;

        [ObservableProperty]
        private string _complianceRate = "N/A";

        [ObservableProperty]
        private string? _vesselId;

        [ObservableProperty]
        private string _vesselName = string.Empty;

        [ObservableProperty]
        private bool _isLoading;

        [ObservableProperty]
        private string _errorMessage = string.Empty;

        [ObservableProperty]
        private ISeries[] _catchSeries = Array.Empty<ISeries>();

        public ReportsAndStatisticsViewModel(
            IApiClient apiClient, 
            IVesselService vesselService,
            ILogger<ReportsAndStatisticsViewModel> logger)
        {
            _apiClient = apiClient ?? throw new ArgumentNullException(nameof(apiClient));
            _vesselService = vesselService ?? throw new ArgumentNullException(nameof(vesselService));
            _logger = logger ?? throw new ArgumentNullException(nameof(logger));
        }

        /// <summary>
        /// Initialize: Load vessel list and auto-select first vessel
        /// </summary>
        public async Task InitializeAsync()
        {
            try
            {
                IsLoading = true;
                _logger.LogInformation("Initializing Reports & Statistics: Loading vessels...");

                // Load vessel list
                var result = await _vesselService.GetVesselsAsync(
                    page: 1, 
                    pageSize: 100, 
                    sortBy: "vesselName", 
                    sortOrder: "asc", 
                    searchTerm: null, 
                    CancellationToken.None
                );

                if (result?.Data != null && result.Data.Any())
                {
                    Vessels = new ObservableCollection<VesselDto>(result.Data);
                    
                    // Auto-select first vessel
                    SelectedVessel = Vessels.First();
                    
                    _logger.LogInformation("Loaded {Count} vessels, selected: {VesselName}", 
                        Vessels.Count, SelectedVessel.VesselName);
                }
                else
                {
                    _logger.LogWarning("No vessels found");
                    ErrorMessage = "Không tìm thấy tàu nào. Vui lòng thêm tàu trước.";
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to load vessels");
                ErrorMessage = $"Lỗi khi tải danh sách tàu: {ex.Message}";
            }
            finally
            {
                IsLoading = false;
            }
        }

        /// <summary>
        /// When vessel selection changes, reload statistics
        /// </summary>
        partial void OnSelectedVesselChanged(VesselDto? value)
        {
            if (value != null)
            {
                _logger.LogInformation("Vessel changed to: {VesselName} ({VesselId})", 
                    value.VesselName, value.Id);
                
                VesselId = value.Id;
                VesselName = value.VesselName ?? "Unknown";
                
                // Reload statistics for new vessel
                _ = LoadStatisticsAsync();
            }
        }

        [RelayCommand]
        private async Task LoadStatisticsAsync()
        {
            try
            {
                IsLoading = true;
                ErrorMessage = string.Empty;
                
                // Require vesselId to load stats
                if (string.IsNullOrEmpty(VesselId))
                {
                    ErrorMessage = "Vui lòng chọn tàu để xem thống kê.";
                    _logger.LogWarning("No vesselId provided for statistics");
                    SetDefaultValues();
                    return;
                }

                _logger.LogInformation("Loading reports statistics for vessel {VesselId}...", VesselId);
                
                var endpoint = $"/api/dashboard?vesselId={VesselId}";
                var response = await _apiClient.GetAsync<ApiResponse<DashboardStatsResponse>>(endpoint, CancellationToken.None);
                var stats = response?.Data;

                if (stats != null)
                {
                    // Update vessel info
                    VesselName = stats.VesselName;
                    
                    // Map stats to ViewModel properties
                    TotalTrips = stats.Stats.TotalTrips;
                    
                    // Format catch weight (convert to tons)
                    var catchKg = stats.Stats.TotalCatchWeightKg;
                    TotalCatch = catchKg >= 1000 
                        ? $"{catchKg / 1000:N1} tấn" 
                        : $"{catchKg:N0} kg";
                    
                    // Fetch violations stats
                    await LoadViolationsAsync();
                    
                    // Load catch distribution chart
                    await LoadCatchChartAsync();
                    
                    // Calculate compliance rate based on operational state
                    if (stats.OperationalState.IsCompliant && stats.Stats.TotalTrips > 0)
                    {
                        // Calculate based on violations vs total trips
                        var compliantTrips = stats.Stats.TotalTrips - Violations;
                        var rate = stats.Stats.TotalTrips > 0 
                            ? (compliantTrips * 100.0) / stats.Stats.TotalTrips 
                            : 100.0;
                        ComplianceRate = $"{Math.Max(0, rate):F0}%";
                    }
                    else
                    {
                        ComplianceRate = "N/A";
                    }
                    
                    _logger.LogInformation("Statistics loaded successfully for vessel {VesselName}", VesselName);
                }
                else
                {
                    _logger.LogWarning("API returned no data");
                    ErrorMessage = "Không thể tải dữ liệu thống kê từ API.";
                    SetDefaultValues();
                }
            }           
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to load statistics from API");
                ErrorMessage = $"Lỗi khi tải thống kê: {ex.Message}";
                SetDefaultValues();
            }
            finally
            {
                IsLoading = false;
            }
        }

        private void SetDefaultValues()
        {
            TotalTrips = 0;
            TotalCatch = "0 kg";
            Violations = 0;
            ComplianceRate = "N/A";
        }

        private async Task LoadViolationsAsync()
        {
            try
            {
                if (string.IsNullOrEmpty(VesselId))
                {
                    Violations = 0;
                    return;
                }

                _logger.LogInformation("Loading violations for vessel {VesselId}...", VesselId);
                
                var endpoint = $"/api/violations/stats?vesselId={VesselId}";
                var response = await _apiClient.GetAsync<ApiResponse<ViolationStatsResponse>>(endpoint, CancellationToken.None);
                
                if (response?.Data != null)
                {
                    Violations = response.Data.Unresolved; // Show unresolved violations count
                    _logger.LogInformation("Loaded {Count} unresolved violations", Violations);
                }
                else
                {
                    Violations = 0;
                }
            }
            catch (Exception ex)
            {
                _logger.LogWarning(ex, "Failed to load violations, defaulting to 0");
                Violations = 0;
            }
        }

        private async Task LoadCatchChartAsync()
        {
            try
            {
                if (string.IsNullOrEmpty(VesselId))
                {
                    // Show placeholder when no vessel selected
                    CatchSeries = CreateNoDataSeries();
                    return;
                }

                _logger.LogInformation("Loading catch distribution chart for vessel {VesselId}...", VesselId);
                
                var currentYear = DateTime.Now.Year;
                var endpoint = $"/api/reports/catch-by-species?vesselId={VesselId}&year={currentYear}";
                var response = await _apiClient.GetAsync<ApiResponse<CatchBySpeciesDto[]>>(endpoint, CancellationToken.None);
                
                if (response?.Data != null && response.Data.Length > 0)
                {
                    // Custom color palette matching design system
                    var colors = new[]
                    {
                        SKColor.Parse("#0078D4"), // Primary Blue
                        SKColor.Parse("#10B981"), // Success Green
                        SKColor.Parse("#F59E0B"), // Warning Orange
                        SKColor.Parse("#8B5CF6"), // Purple
                        SKColor.Parse("#06B6D4"), // Cyan
                        SKColor.Parse("#EC4899"), // Pink
                        SKColor.Parse("#6366F1"), // Indigo
                    };

                    var series = response.Data.Select((item, index) => new PieSeries<double>
                    {
                        Values = new[] { item.Value },
                        Name = item.Name,
                        DataLabelsPaint = new SolidColorPaint(SKColors.White),
                        DataLabelsSize = 12,
                        DataLabelsPosition = LiveChartsCore.Measure.PolarLabelsPosition.Middle,
                        DataLabelsFormatter = point => $"{point.Coordinate.PrimaryValue:N0} kg",
                        Fill = new SolidColorPaint(colors[index % colors.Length]),
                    }).ToArray<ISeries>();

                    CatchSeries = series;
                    _logger.LogInformation("Loaded {Count} species for chart", response.Data.Length);
                }
                else
                {
                    _logger.LogInformation("No catch data available for chart");
                    CatchSeries = CreateNoDataSeries();
                }
            }
            catch (Exception ex)
            {
                _logger.LogWarning(ex, "Failed to load catch chart data");
                CatchSeries = CreateNoDataSeries();
            }
        }

        private ISeries[] CreateNoDataSeries()
        {
            // Show a grey placeholder circle when no data
            return new ISeries[]
            {
                new PieSeries<double>
                {
                    Values = new[] { 1.0 },
                    Name = "Không có dữ liệu",
                    Fill = new SolidColorPaint(SKColor.Parse("#E5E7EB")),
                    DataLabelsPaint = new SolidColorPaint(SKColor.Parse("#6B7280")),
                    DataLabelsSize = 14,
                }
            };
        }

        [RelayCommand]
        private async Task RefreshAsync()
        {
            await LoadStatisticsAsync();
        }

        [RelayCommand]
        private void ExportReport()
        {
            // TODO: Implement report export
            _logger.LogInformation("Export report requested");
        }

        [RelayCommand]
        private void SelectDateRange()
        {
            // TODO: Implement date range selection
            _logger.LogInformation("Date range selection requested");
        }
    }
}
