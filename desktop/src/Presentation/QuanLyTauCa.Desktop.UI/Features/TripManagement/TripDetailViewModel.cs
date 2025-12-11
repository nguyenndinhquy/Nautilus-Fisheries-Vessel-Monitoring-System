using System;
using System.Collections.ObjectModel;
using System.Threading.Tasks;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using QuanLyTauCa.Desktop.UI.Models;

namespace QuanLyTauCa.Desktop.UI.Features.TripManagement
{
    public partial class TripDetailViewModel : ObservableObject
    {
        private readonly Action _goBack;

        [ObservableProperty]
        private TripModel? _trip;

        [ObservableProperty]
        private bool _isLoading;

        public ObservableCollection<CatchLogModel> CatchLogs { get; } = new();
        public ObservableCollection<string> CrewMembers { get; } = new();

        public TripDetailViewModel(Action goBack)
        {
            _goBack = goBack;
        }

        public async Task LoadTripAsync(string tripId)
        {
            IsLoading = true;
            try
            {
                await Task.Delay(500); // Simulate API

                // Mock Trip Data
                Trip = new TripModel
                {
                    Id = tripId,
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
                };

                // Mock Crew
                CrewMembers.Clear();
                CrewMembers.Add("Nguyễn Văn A (Thuyền trưởng)");
                CrewMembers.Add("Trần Văn B (Máy trưởng)");
                CrewMembers.Add("Lê Văn C (Thuyền viên)");
                CrewMembers.Add("Phạm Văn D (Thuyền viên)");

                // Mock Catch Logs
                CatchLogs.Clear();
                CatchLogs.Add(new CatchLogModel { Timestamp = DateTime.Now.AddDays(-4), Species = "Cá Ngừ", WeightKg = 500, Note = "Khu vực A1" });
                CatchLogs.Add(new CatchLogModel { Timestamp = DateTime.Now.AddDays(-3), Species = "Mực Ống", WeightKg = 300, Note = "Khu vực A2" });
                CatchLogs.Add(new CatchLogModel { Timestamp = DateTime.Now.AddDays(-1), Species = "Cá Thu", WeightKg = 700, Note = "Khu vực B1" });
            }
            finally
            {
                IsLoading = false;
            }
        }

        [RelayCommand]
        private void GoBack()
        {
            _goBack?.Invoke();
        }

        [RelayCommand]
        private void AddCatchLog()
        {
            // TODO: Show dialog to add catch log
        }
    }
}
