using System;
using System.Threading.Tasks;
using System.Timers;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using QuanLyTauCa.Application.Common.Interfaces;

namespace QuanLyTauCa.Desktop.UI.Features.Home
{
    /// <summary>
    /// ViewModel for Dashboard/Home screen showing KPIs and quick stats
    /// Purpose: Display real-time statistics from backend API (GET /api/dashboard)
    /// </summary>
    public partial class HomeViewModel : ObservableObject
    {
        private readonly IApiClient _apiClient;
        private readonly Timer _refreshTimer;

        // KPI Properties - Vessel Status
        [ObservableProperty]
        private string _onlineVesselsCount = "0";

        [ObservableProperty]
        private string _onlineVesselsTrend = "";

        [ObservableProperty]
        private string _offlineVesselsCount = "0";

        [ObservableProperty]
        private string _offlineVesselsTrend = "";

        [ObservableProperty]
        private string _newViolationsCount = "0";

        [ObservableProperty]
        private string _newViolationsTrend = "";

        // Task Queue Properties
        [ObservableProperty]
        private string _pendingApprovalsCount = "0";

        [ObservableProperty]
        private string _unreadAlertsCount = "0";

        [ObservableProperty]
        private string _lastUpdateText = "Đang tải...";

        [ObservableProperty]
        private bool _isLoading;

        public HomeViewModel(IApiClient apiClient)
        {
            _apiClient = apiClient;

            // Setup auto-refresh timer (30 seconds)
            _refreshTimer = new Timer(30000);
            _refreshTimer.Elapsed += OnRefreshTimerElapsed;
            _refreshTimer.AutoReset = true;

            // Initial load
            _ = LoadDashboardDataAsync();
            
            // Start timer
            _refreshTimer.Start();
        }

        /// <summary>
        /// Load dashboard statistics from API
        /// Endpoint: GET /api/dashboard
        /// </summary>
        private async Task LoadDashboardDataAsync()
        {
            IsLoading = true;
            try
            {
                // Call dashboard API
                // TODO: Uncomment when backend is ready
                // var response = await _apiClient.GetAsync<DashboardApiResponse>("api/dashboard");
                // OnlineVesselsCount = response.OnlineVessels.ToString();
                // OfflineVesselsCount = response.OfflineVessels.ToString();
                // NewViolationsCount = response.NewViolations.ToString();
                // PendingApprovalsCount = response.PendingApprovals.ToString();
                // UnreadAlertsCount = response.UnreadAlerts.ToString();
                
                await Task.Delay(500); // Temporary delay

                // Placeholder until API is ready
                OnlineVesselsCount = "0";
                OnlineVesselsTrend = "Chờ API";
                
                OfflineVesselsCount = "0";
                OfflineVesselsTrend = "Chờ API";
                
                NewViolationsCount = "0";
                NewViolationsTrend = "Chờ API";

                PendingApprovalsCount = "0";
                UnreadAlertsCount = "0";

                LastUpdateText = $"Cập nhật: {DateTime.Now:HH:mm:ss dd/MM/yyyy}";
            }
            catch (Exception ex)
            {
                Console.WriteLine($"❌ Error loading dashboard: {ex.Message}");
                LastUpdateText = "Lỗi tải dữ liệu";
            }
            finally
            {
                IsLoading = false;
            }
        }

        /// <summary>
        /// Manual refresh command for user-triggered refresh
        /// </summary>
        [RelayCommand]
        private async Task RefreshAsync()
        {
            await LoadDashboardDataAsync();
        }

        /// <summary>
        /// Auto-refresh timer handler
        /// </summary>
        private async void OnRefreshTimerElapsed(object? sender, ElapsedEventArgs e)
        {
            await LoadDashboardDataAsync();
        }

        /// <summary>
        /// Cleanup timer on disposal
        /// </summary>
        ~HomeViewModel()
        {
            _refreshTimer?.Stop();
            _refreshTimer?.Dispose();
        }
    }
}
