using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Interfaces.Services;
using QuanLyTauCa.Application.DTOs;
using QuanLyTauCa.Desktop.UI.Common.Services;
using QuanLyTauCa.Domain.Enums;

namespace QuanLyTauCa.Desktop.UI.Features.Vessels
{
    public partial class VesselDetailViewModel : ObservableObject
    {
        private readonly IVesselService _vesselService;
        private readonly IUserService _userService;
        private readonly ILoggingService _logger;
        private readonly IDialogService _dialogService;
        private readonly Action _goBack;
        
        private string? _vesselId; // Null = Create mode, Value = Edit mode

        // Form fields
        [ObservableProperty]
        private string _vesselCode = string.Empty;

        [ObservableProperty]
        private string _vesselName = string.Empty;

        [ObservableProperty]
        private string? _selectedOwnerId;

        [ObservableProperty]
        [NotifyPropertyChangedFor(nameof(HasSelectedOwner))]
        private OwnerDto? _selectedOwner;

        [ObservableProperty]
        private string? _vesselType;

        [ObservableProperty]
        private decimal? _lengthMeters;

        [ObservableProperty]
        private decimal? _grossTonnage;

        [ObservableProperty]
        private int? _enginePowerHp;

        [ObservableProperty]
        private int? _buildYear;

        [ObservableProperty]
        private string? _registrationPort;

        [ObservableProperty]
        private string? _imoNumber;

        [ObservableProperty]
        private string? _vmsDeviceId;

        [ObservableProperty]
        private VesselStatus _status = VesselStatus.Active;

        // UI State
        [ObservableProperty]
        private bool _isLoading;

        [ObservableProperty]
        [NotifyPropertyChangedFor(nameof(SaveButtonText))]
        private bool _isSaving;

        [ObservableProperty]
        private string _errorMessage = string.Empty;

        [ObservableProperty]
        private string _pageTitle = "Đăng ký Tàu cá mới";

        // Dropdowns
        public ObservableCollection<OwnerDto> FleetOwners { get; } = new();
        public ObservableCollection<string> VesselTypes { get; } = new()
        {
            "Trawlers",
            "Purse Seiners",
            "Longliners",
            "Gillnetters",
            "Crab Boats"
        };
        public ObservableCollection<VesselStatus> VesselStatuses { get; } = new()
        {
            VesselStatus.Active,
            VesselStatus.Inactive,
            VesselStatus.Maintenance,
            VesselStatus.Decommissioned
        };

        // Validation errors
        [ObservableProperty]
        private string? _vesselCodeError;

        [ObservableProperty]
        private string? _ownerError;

        public bool IsEditMode => _vesselId != null;

        public string SaveButtonText
        {
            get
            {
                if (IsSaving)
                    return "Đang lưu...";
                return IsEditMode ? "Cập nhật" : "Đăng ký";
            }
        }

        public bool HasSelectedOwner => SelectedOwner != null;

        public int CurrentYear => DateTime.Now.Year;

        // Design-time constructor
        public VesselDetailViewModel()
        {
            _vesselService = null!;
            _userService = null!;
            _logger = null!;
            _dialogService = null!;
            _goBack = () => { };
        }

        // Permissions
        [ObservableProperty]
        private string _userRole = string.Empty;

        [ObservableProperty]
        private bool _canManageVessels;

        public VesselDetailViewModel(
            IVesselService vesselService,
            IUserService userService,
            ILoggingService logger,
            IDialogService dialogService,
            Action goBack)
        {
            _vesselService = vesselService;
            _userService = userService;
            _logger = logger;
            _dialogService = dialogService;
            _goBack = goBack;
        }

        public void SetCurrentUserRole(string role)
        {
            UserRole = role;
            CanManageVessels = role is "admin" or "government";
            _logger.LogInformation("VesselDetailViewModel role set to: {Role}, CanManageVessels: {CanManage}", role, CanManageVessels);
        }

        public async Task InitializeAsync(string? vesselId = null)
        {
            _vesselId = vesselId;
            PageTitle = vesselId == null ? "Đăng ký Tàu cá mới" : "Chỉnh sửa thông tin Tàu";

            // Load fleet owners in background (non-blocking)
            _ = LoadFleetOwnersAsync();

            if (_vesselId != null)
            {
                await LoadVesselAsync(_vesselId);
            }
        }

        private async Task LoadFleetOwnersAsync()
        {
            try
            {
                IsLoading = true;
                _logger.LogInformation("Loading fleet owners from API");
                
                var owners = await _userService.GetFleetOwnersAsync();
                
                FleetOwners.Clear();
                foreach (var owner in owners)
                {
                    FleetOwners.Add(new OwnerDto
                    {
                        Id = owner.Id,
                        FullName = owner.FullName,
                        Phone = owner.Phone ?? string.Empty,
                        Email = owner.Email ?? string.Empty
                    });
                }

                _logger.LogInformation("Loaded {Count} fleet owners from API", FleetOwners.Count);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to load fleet owners from API");
                ErrorMessage = "Không thể tải danh sách chủ tàu: " + ex.Message;
            }
            finally
            {
                IsLoading = false;
            }
        }

        public async Task LoadVesselAsync(string vesselId)
        {
            try
            {
                IsLoading = true;
                ErrorMessage = string.Empty;

                _logger.LogInformation("Loading vessel {VesselId} from API", vesselId);
                
                var vessel = await _vesselService.GetVesselByIdAsync(vesselId, CancellationToken.None);
                
                // Populate form fields
                VesselCode = vessel.VesselCode;
                VesselName = vessel.VesselName;
                SelectedOwnerId = vessel.OwnerId;
                SelectedOwner = FleetOwners.FirstOrDefault(o => o.Id == SelectedOwnerId);
                VesselType = vessel.VesselType;
                LengthMeters = vessel.LengthMeters;
                GrossTonnage = vessel.GrossTonnage ?? 0;
                EnginePowerHp = vessel.EnginePowerHp ?? 0;
                BuildYear = vessel.BuildYear;
                RegistrationPort = vessel.RegistrationPort;
                ImoNumber = vessel.ImoNumber;
                VmsDeviceId = vessel.VmsDeviceId;
                Status = vessel.Status;
                
                _logger.LogInformation("Successfully loaded vessel {VesselCode}", vessel.VesselCode);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to load vessel from API");
                ErrorMessage = $"Lỗi tải thông tin tàu: {ex.Message}";
            }
            finally
            {
                IsLoading = false;
            }
        }

        [RelayCommand]
        private async Task SaveAsync()
        {
            if (!ValidateForm())
            {
                return;
            }

            try
            {
                IsSaving = true;
                ErrorMessage = string.Empty;

                if (IsEditMode)
                {
                    // Update existing vessel
                    var updateRequest = new QuanLyTauCa.Application.DTOs.UpdateVesselRequest
                    {
                        VesselName = VesselName,
                        OwnerId = SelectedOwnerId,
                        VesselType = VesselType,
                        LengthMeters = LengthMeters,
                        GrossTonnage = GrossTonnage,
                        EnginePowerHp = EnginePowerHp,
                        BuildYear = BuildYear,
                        RegistrationPort = RegistrationPort,
                        ImoNumber = ImoNumber,
                        VmsDeviceId = VmsDeviceId,
                        Status = Status.ToString().ToLower()
                    };

                    await _vesselService.UpdateVesselAsync(_vesselId!, updateRequest, CancellationToken.None);
                    _logger.LogInformation("Vessel {VesselId} updated successfully", _vesselId);
                    await _dialogService.ShowInformationAsync("Thành công", "Cập nhật thông tin tàu thành công!");
                }
                else
                {
                    // Create new vessel
                    var createRequest = new QuanLyTauCa.Application.DTOs.CreateVesselRequest
                    {
                        VesselCode = VesselCode,
                        VesselName = VesselName,
                        OwnerId = SelectedOwnerId!,
                        VesselType = VesselType,
                        LengthMeters = LengthMeters,
                        GrossTonnage = GrossTonnage,
                        EnginePowerHp = EnginePowerHp,
                        BuildYear = BuildYear,
                        RegistrationPort = RegistrationPort,
                        ImoNumber = ImoNumber,
                        VmsDeviceId = VmsDeviceId,
                        Status = "active"
                    };

                    await _vesselService.CreateVesselAsync(createRequest, CancellationToken.None);
                    _logger.LogInformation("Vessel {VesselCode} created successfully", createRequest.VesselCode ?? "UNKNOWN");
                    await _dialogService.ShowInformationAsync("Thành công", "Đăng ký tàu thành công!");
                }

                _goBack();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to save vessel");
                ErrorMessage = $"Lỗi lưu thông tin: {ex.Message}";
                await _dialogService.ShowInformationAsync("Lỗi", ErrorMessage);
            }
            finally
            {
                IsSaving = false;
            }
        }

        private bool ValidateForm()
        {
            bool isValid = true;
            VesselCodeError = null;
            OwnerError = null;

            // Vessel Code validation
            if (string.IsNullOrWhiteSpace(VesselCode))
            {
                VesselCodeError = "Mã tàu là bắt buộc";
                isValid = false;
            }
            else if (VesselCode.Length < 3)
            {
                VesselCodeError = "Mã tàu phải có ít nhất 3 ký tự";
                isValid = false;
            }

            // Owner validation
            if (string.IsNullOrWhiteSpace(SelectedOwnerId))
            {
                OwnerError = "Chủ tàu là bắt buộc";
                isValid = false;
            }

            // Positive number validation
            if (LengthMeters.HasValue && LengthMeters.Value <= 0)
            {
                ErrorMessage = "Chiều dài phải lớn hơn 0";
                isValid = false;
            }

            if (EnginePowerHp.HasValue && EnginePowerHp.Value <= 0)
            {
                ErrorMessage = "Công suất máy phải lớn hơn 0";
                isValid = false;
            }

            // Build year validation
            if (BuildYear.HasValue && BuildYear.Value > DateTime.Now.Year)
            {
                ErrorMessage = $"Năm đóng không được lớn hơn năm hiện tại ({DateTime.Now.Year})";
                isValid = false;
            }

            return isValid;
        }

        [RelayCommand]
        private void Cancel()
        {
            _goBack();
        }

        partial void OnSelectedOwnerChanged(OwnerDto? value)
        {
            SelectedOwnerId = value?.Id;
        }
    }

    // Helper DTO for owner dropdown
    public class OwnerDto
    {
        public required string Id { get; init; }
        public required string FullName { get; init; }
        public string? Phone { get; init; }
        public string? Email { get; init; }

        public string DisplayName => $"{FullName} - {Phone}";
    }
}
