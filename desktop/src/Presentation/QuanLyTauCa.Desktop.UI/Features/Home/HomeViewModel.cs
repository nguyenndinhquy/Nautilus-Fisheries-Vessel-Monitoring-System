using System;
using System.Threading.Tasks;
using System.Timers;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;

namespace QuanLyTauCa.Desktop.UI.Features.Home
{
    public partial class HomeViewModel : ObservableObject
    {
        private readonly Timer _refreshTimer;

        // KPI Properties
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

        public HomeViewModel()
        {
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
        /// Load dashboard statistics
        /// </summary>
        private async Task LoadDashboardDataAsync()
        {
            IsLoading = true;
            try
            {
                // TODO: Call API to get real dashboard stats
                // For now, use mock data
                await Task.Delay(500); // Simulate API call

                // Mock KPI data
                OnlineVesselsCount = "47";
                OnlineVesselsTrend = "+5 từ hôm qua";
                
                OfflineVesselsCount = "3";
                OfflineVesselsTrend = "-1 từ hôm qua";
                
                NewViolationsCount = "2";
                NewViolationsTrend = "Hôm nay";

                // Mock task queue data
                PendingApprovalsCount = "8";
                UnreadAlertsCount = "5";

                LastUpdateText = $"Cập nhật lần cuối: {DateTime.Now:HH:mm:ss dd/MM/yyyy}";
            }
            catch (Exception ex)
            {
                // TODO: Log error
                Console.WriteLine($"Error loading dashboard: {ex.Message}");
                LastUpdateText = "Lỗi tải dữ liệu";
            }
            finally
            {
                IsLoading = false;
            }
        }

        /// <summary>
        /// Auto-refresh timer handler
        /// </summary>
        private async void OnRefreshTimerElapsed(object? sender, ElapsedEventArgs e)
        {
            await LoadDashboardDataAsync();
        }

        /// <summary>
        /// Navigate to Monitoring & Map
        /// </summary>
        [RelayCommand]
        private void NavigateToMonitoring()
        {
            // TODO: Implement navigation
            // This should be handled by parent DashboardViewModel
        }

        /// <summary>
        /// Navigate to Trip Management
        /// </summary>
        [RelayCommand]
        private void NavigateToTrips()
        {
            // TODO: Implement navigation
        }

        /// <summary>
        /// Navigate to Vessel Management
        /// </summary>
        [RelayCommand]
        private void NavigateToVessels()
        {
            // TODO: Implement navigation
        }

        /// <summary>
        /// Navigate to Reports
        /// </summary>
        [RelayCommand]
        private void NavigateToReports()
        {
            // TODO: Implement navigation
        }

        /// <summary>
        /// Navigate to Approvals Queue
        /// </summary>
        [RelayCommand]
        private void NavigateToApprovals()
        {
            // TODO: Navigate to approvals/trip management
        }

        /// <summary>
        /// Navigate to Alerts/Violations
        /// </summary>
        [RelayCommand]
        private void NavigateToAlerts()
        {
            // TODO: Navigate to violations view
        }

        /// <summary>
        /// Cleanup
        /// </summary>
        ~HomeViewModel()
        {
            _refreshTimer?.Stop();
            _refreshTimer?.Dispose();
        }
    }
}
