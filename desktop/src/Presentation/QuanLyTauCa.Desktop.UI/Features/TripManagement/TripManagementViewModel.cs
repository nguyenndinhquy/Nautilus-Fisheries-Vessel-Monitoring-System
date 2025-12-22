using System;
using System.Collections.ObjectModel;
using System.Net.Http;
using System.Threading.Tasks;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Features.Trips;
using QuanLyTauCa.Desktop.UI.Models;

namespace QuanLyTauCa.Desktop.UI.Features.TripManagement
{
    public partial class TripManagementViewModel : ObservableObject
    {
        private readonly IApiClient _apiClient;
        private readonly Action<string>? _navigateToDetail;
        private readonly Action? _navigateToCreate;

        private readonly GetTripsQueryHandler _getTripsHandler;

        [ObservableProperty]
        private bool _isLoading;

        [ObservableProperty]
        private string _selectedFilter = "All";

        [ObservableProperty]
        private int _currentPage = 1;

        [ObservableProperty]
        private int _totalCount;

        private const int PageSize = 20;

        private ObservableCollection<TripModel> _allTrips = new();

private ObservableCollection<TripModel> _filteredTrips = new();

public ObservableCollection<TripModel> FilteredTrips => _filteredTrips;

        // Constructor for DI
        public TripManagementViewModel(IApiClient apiClient)
        {
            _apiClient = apiClient;
            _getTripsHandler = new GetTripsQueryHandler(_apiClient);
        }

        // Constructor for manual instantiation with navigation callbacks
        public TripManagementViewModel(IApiClient apiClient, Action<string> navigateToDetail, Action navigateToCreate)
        {
            _apiClient = apiClient;
            _navigateToDetail = navigateToDetail;
            _navigateToCreate = navigateToCreate;
            _getTripsHandler = new GetTripsQueryHandler(_apiClient);
        }

        public async Task InitializeAsync()
        {
            QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Clear();
            QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write("=== InitializeAsync START ===");
            
            try
            {
                QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write("Calling LoadTripsAsync");
                await LoadTripsAsync();
                QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write("LoadTripsAsync returned");
            }
            catch (Exception ex)
            {
                QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write($"EXCEPTION: {ex.GetType().Name} - {ex.Message}");
            }
        }

        private async Task LoadTripsAsync()
        {
            QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write(">>> INSIDE LoadTripsAsync");
            
            // HACK: Use window title for debugging since console doesn't show
            if (Avalonia.Application.Current?.ApplicationLifetime is Avalonia.Controls.ApplicationLifetimes.IClassicDesktopStyleApplicationLifetime desktop)
            {
                if (desktop.MainWindow != null)
                    desktop.MainWindow.Title = "Loading trips...";
            }
            QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write("DEBUG: Updated window title");
            
            Console.WriteLine($"🔍 LoadTripsAsync called. Filter:  {SelectedFilter}, Page: {CurrentPage}");
            QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write($"DEBUG: CurrentFilter={SelectedFilter}, Page={CurrentPage}");
            
            IsLoading = true;
            QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write("DEBUG: Set IsLoading=true");

            try
            {
                string? tripStatus = null;
                string? approvalStatus = null;
                QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write("DEBUG: Initialized status vars");

                switch (SelectedFilter)
                {
                    case "OnSea":
                        tripStatus = "in_progress";
                        break;
                    case "Pending":
                        approvalStatus = "pending";
                        break;
                    case "Completed":
                        tripStatus = "completed";
                        break;
                    case "All":
                    default:
                        break;
                }
                QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write($"DEBUG: Switch case done. tripStatus={tripStatus}, approvalStatus={approvalStatus}");

                Console.WriteLine($"📞 Calling API: tripStatus={tripStatus ?? "null"}, approvalStatus={approvalStatus ?? "null"}, page={CurrentPage}");

                var query = new GetTripsQuery
                {
                    Page = CurrentPage,
                    Limit = PageSize,
                    Status = tripStatus,
                    ApprovalStatus = approvalStatus
                };
                QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write("DEBUG: Created GetTripsQuery object");

                if (_getTripsHandler == null)
                {
                    QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write("CRITICAL ERROR: _getTripsHandler IS NULL!");
                    throw new InvalidOperationException("_getTripsHandler is null");
                }
                QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write("DEBUG: _getTripsHandler is NOT null, calling Handle...");

                var response = await _getTripsHandler.Handle(query);
                QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write("DEBUG: _getTripsHandler.Handle RETURNED");

                _allTrips.Clear();
                FilteredTrips.Clear();
                QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write("DEBUG: Cleared collections");

                if (response?.Data != null && response.Data.Count > 0)
                {
                    QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write($"DEBUG: Got {response.Data.Count} items");
                    Console.WriteLine($"✅ API returned {response.Data.Count} trips");
                    
                    foreach (var trip in response.Data)
                    {
                        var tripModel = new TripModel
                        {
                            Id = trip.Id,
                            TripCode = trip.TripCode,
                            VesselName = trip.Vessel?.Name ?? "N/A",
                            VesselNumber = trip.Vessel?.VesselCode ?? "N/A",
                            CaptainName = trip.CaptainName ?? "N/A",
                            DepartureDate = trip.DepartureDate,
                            ExpectedReturnDate = trip.ExpectedReturnDate,
                            Status = MapApiStatusToUI(trip.Status)
                        };

                        _allTrips.Add(tripModel);
                        FilteredTrips.Add(tripModel);
                    }
                    QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write("DEBUG: Added items to collection");

                    TotalCount = FilteredTrips.Count;
                    Console.WriteLine($"✅ Loaded {FilteredTrips.Count} trips. TotalCount={TotalCount}");
                }
                else
                {
                    QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write("DEBUG: Response data is null or empty");
                    Console.WriteLine("⚠️ API returned empty data");
                    TotalCount = 0;
                }
            }
            catch (Exception ex)
            {
                QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write($"ERROR CAUGHT: {ex.GetType().Name}");
                QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write($"ERROR MESSAGE: {ex.Message}");
                QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write($"STACK TRACE: {ex.StackTrace}");
                
                Console.WriteLine($"❌ Exception in LoadTripsAsync: {ex.Message}");
                
                _allTrips.Clear();
                FilteredTrips.Clear();
                TotalCount = 0;

                if (Avalonia.Application.Current?.ApplicationLifetime is Avalonia.Controls.ApplicationLifetimes.IClassicDesktopStyleApplicationLifetime desktop3)
                {
                    if (desktop3.MainWindow != null)
                        desktop3.MainWindow.Title = $"ERROR: {ex.Message.Substring(0, Math.Min(50, ex.Message.Length))}";
                }
                
                throw;
            }
            finally
            {
                IsLoading = false;
                QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write("DEBUG: Finally block - IsLoading=false");
            }
        }

        private string MapApiStatusToUI(string apiStatus)
        {
            return apiStatus?.ToLowerInvariant() switch
            {
                "draft" => "Pending",
                "pending" => "Pending",
                "approved" => "Pending",
                "in_progress" => "OnSea",
                "returning" => "OnSea",
                "completed" => "Completed",
                _ => "Pending"
            };
        }

        partial void OnSelectedFilterChanged(string value)
        {
            CurrentPage = 1;
            _ = LoadTripsAsync();
        }

        [RelayCommand]
        private void SetSelectedFilter(string filter)
        {
            SelectedFilter = filter;
        }

        [RelayCommand]
        private void NavigateToDetail(string tripId)
        {
            _navigateToDetail?.Invoke(tripId);
        }

        [RelayCommand]
        private void CreateTrip()
        {
            _navigateToCreate?.Invoke();
        }

        [RelayCommand]
        private async Task RefreshAsync()
        {
            await LoadTripsAsync();
        }

        [RelayCommand]
        private async Task NextPageAsync()
        {
            CurrentPage++;
            await LoadTripsAsync();
        }

        [RelayCommand]
        private async Task PreviousPageAsync()
        {
            if (CurrentPage > 1)
            {
                CurrentPage--;
                await LoadTripsAsync();
            }
        }
    }
}
