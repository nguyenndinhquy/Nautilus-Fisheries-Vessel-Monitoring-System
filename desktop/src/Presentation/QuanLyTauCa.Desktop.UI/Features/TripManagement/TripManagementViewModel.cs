using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using QuanLyTauCa.Desktop.UI.Models;

namespace QuanLyTauCa.Desktop.UI.Features.TripManagement
{
    public partial class TripManagementViewModel : ObservableObject
    {
        private readonly Action<string>? _navigateToDetail;
        private readonly Action? _navigateToCreate;

        [ObservableProperty]
        private bool _isLoading;

        [ObservableProperty]
        private string _selectedFilter = "All";

        private ObservableCollection<TripModel> _allTrips = new();

        public ObservableCollection<TripModel> FilteredTrips { get; } = new();

        public TripManagementViewModel()
        {
            // Default constructor for DI
        }

        // Constructor for manual instantiation with navigation callbacks
        public TripManagementViewModel(Action<string> navigateToDetail, Action navigateToCreate)
        {
            _navigateToDetail = navigateToDetail;
            _navigateToCreate = navigateToCreate;
        }

        public async Task InitializeAsync()
        {
            await LoadTripsAsync();
        }

        private async Task LoadTripsAsync()
        {
            IsLoading = true;
            try
            {
                // TODO: Replace with API call
                await Task.Delay(500); // Simulate network

                _allTrips.Clear();
                // Mock Data
                _allTrips.Add(new TripModel
                {
                    Id = "TR001",
                    TripCode = "TR-2024-11-001",
                    VesselName = "Tàu Cá 01",
                    VesselNumber = "KG-91234-TS",
                    CaptainName = "Nguyễn Văn A",
                    DepartureDate = DateTime.Now.AddDays(-5),
                    ExpectedReturnDate = DateTime.Now.AddDays(10),
                    DeparturePort = "Cảng Rạch Giá",
                    Status = "OnSea",
                    CrewCount = 12,
                    TotalCatch = 1500
                });

                _allTrips.Add(new TripModel
                {
                    Id = "TR002",
                    TripCode = "TR-2024-11-002",
                    VesselName = "Tàu Cá 02",
                    VesselNumber = "KG-95678-TS",
                    CaptainName = "Trần Văn B",
                    DepartureDate = DateTime.Now.AddDays(-1),
                    ExpectedReturnDate = DateTime.Now.AddDays(14),
                    DeparturePort = "Cảng Tắc Cậu",
                    Status = "Pending", // Chờ xuất bến
                    CrewCount = 10,
                    TotalCatch = 0
                });

                _allTrips.Add(new TripModel
                {
                    Id = "TR003",
                    TripCode = "TR-2024-10-055",
                    VesselName = "Tàu Cá 03",
                    VesselNumber = "KG-99999-TS",
                    CaptainName = "Lê Văn C",
                    DepartureDate = DateTime.Now.AddDays(-30),
                    ReturnDate = DateTime.Now.AddDays(-5),
                    ExpectedReturnDate = DateTime.Now.AddDays(-5),
                    DeparturePort = "Cảng Rạch Giá",
                    ArrivalPort = "Cảng Rạch Giá",
                    Status = "Completed",
                    CrewCount = 15,
                    TotalCatch = 25000
                });

                ApplyFilter();
            }
            finally
            {
                IsLoading = false;
            }
        }

        partial void OnSelectedFilterChanged(string value)
        {
            ApplyFilter();
        }

        private void ApplyFilter()
        {
            FilteredTrips.Clear();
            var query = _allTrips.AsEnumerable();

            if (SelectedFilter != "All")
            {
                query = query.Where(t => t.Status == SelectedFilter);
            }

            foreach (var trip in query)
            {
                FilteredTrips.Add(trip);
            }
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
    }
}
