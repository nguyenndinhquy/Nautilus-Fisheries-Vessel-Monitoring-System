using System;
using System.Collections.ObjectModel;
using System.Threading.Tasks;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using QuanLyTauCa.Desktop.UI.Models;

namespace QuanLyTauCa.Desktop.UI.Features.Vessels
{
    public partial class VesselDetailViewModel : ObservableObject
    {
        private readonly Action _goBack;

        [ObservableProperty]
        private VesselModel? _vessel;

        [ObservableProperty]
        private bool _isLoading;

        [ObservableProperty]
        private string _errorMessage = string.Empty;

        // Mock collections for tabs
        public ObservableCollection<string> Licenses { get; } = new();
        public ObservableCollection<string> History { get; } = new();

        public VesselDetailViewModel(Action goBack)
        {
            _goBack = goBack;
        }

        public async Task LoadVesselAsync(string vesselId)
        {
            IsLoading = true;
            ErrorMessage = string.Empty;

            try
            {
                // TODO: Replace with actual service call
                await Task.Delay(1000); // Simulate API delay

                // Mock Data
                Vessel = new VesselModel
                {
                    Id = vesselId,
                    RegistrationNumber = "KG-91234-TS",
                    Name = "Tàu Cá 01",
                    VesselType = "Lưới Kéo",
                    Status = "ACTIVE",
                    Length = 18.5m,
                    Width = 5.2m,
                    EnginePower = 450,
                    OwnerName = "Nguyễn Văn A",
                    OwnerPhone = "0912345678",
                    HomePort = "Cảng Rạch Giá",
                    BuildYear = 2019,
                    RegistrationDate = DateTime.Now.AddYears(-4),
                    LastInspectionDate = DateTime.Now.AddMonths(-2),
                    NextInspectionDate = DateTime.Now.AddMonths(10),
                    VmsDeviceId = "VMS-001",
                    VmsStatus = "Online"
                };

                // Mock Licenses
                Licenses.Clear();
                Licenses.Add("Giấy phép khai thác thủy sản - Hết hạn: 12/2025");
                Licenses.Add("Giấy chứng nhận an toàn kỹ thuật - Hết hạn: 10/2024");
                Licenses.Add("Bảo hiểm tàu cá - Hết hạn: 01/2025");

                // Mock History
                History.Clear();
                History.Add("26/11/2024: Cập nhật thông tin đăng kiểm");
                History.Add("20/11/2024: Thay đổi thuyền trưởng");
                History.Add("15/10/2024: Gia hạn giấy phép khai thác");
            }
            catch (Exception ex)
            {
                ErrorMessage = $"Lỗi tải dữ liệu: {ex.Message}";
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
        private void EditVessel()
        {
            // TODO: Navigate to Edit view
        }
    }
}
