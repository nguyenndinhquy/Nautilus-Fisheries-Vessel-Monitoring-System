using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Interfaces.Services;
using QuanLyTauCa.Application.Features.Trips;
using QuanLyTauCa.Desktop.UI.Common.Services;
using Microsoft.Extensions.DependencyInjection;

namespace QuanLyTauCa.Desktop.UI.Features.TripManagement;

public partial class CreateTripViewModel : ObservableObject
{
    private readonly IApiClient _apiClient;
    private readonly ILoggingService _logger;
    private readonly IDialogService _dialogService;
    private readonly IVesselService _vesselService;
    private readonly Action _goBack;

    // Command handler
    private readonly CreateTripCommandHandler _createTripHandler;

    [ObservableProperty]
    private bool _isLoading;

    [ObservableProperty]
    private string? _errorMessage;

    [ObservableProperty]
    private VesselItem? _selectedVessel;

    [ObservableProperty]
    private string _departurePort = string.Empty;

    [ObservableProperty]
    private DateTimeOffset _departureDate = DateTimeOffset.Now;

    [ObservableProperty]
    private DateTimeOffset _expectedReturnDate = DateTimeOffset.Now.AddDays(7);

    [ObservableProperty]
    private string? _validationError;

    public ObservableCollection<VesselItem> Vessels { get; } = new();
    public ObservableCollection<CrewMemberItem> AvailableCrew { get; } = new();
    public ObservableCollection<string> SelectedCrewIds { get; } = new();

    public CreateTripViewModel(
        IApiClient apiClient,
        IVesselService vesselService,
        ILoggingService logger,
        IDialogService dialogService,
        Action goBack)
    {
        _apiClient = apiClient;
        _vesselService = vesselService;
        _logger = logger;
        _dialogService = dialogService;
        _goBack = goBack;

        _createTripHandler = new CreateTripCommandHandler(_apiClient);
    }

    public async Task InitializeAsync()
    {
        IsLoading = true;
        ErrorMessage = null;

        try
        {
            // Load vessels from API using IVesselService
            var vesselsResult = await _vesselService.GetVesselsAsync(
                page: 1,
                pageSize: 100,
                sortBy: "vesselName",
                sortOrder: "asc",
                searchTerm: null,
                CancellationToken.None
            );

            Vessels.Clear();
            if (vesselsResult?.Data != null)
            {
                foreach (var vessel in vesselsResult.Data)
                {
                    Vessels.Add(new VesselItem
                    {
                        Id = vessel.Id,
                        Name = vessel.VesselName ?? "Unknown",
                        RegistrationNumber = vessel.VesselCode,
                        DisplayName = $"{vessel.VesselName} ({vessel.VesselCode})"
                    });
                }
            }

            _logger.LogInformation("Loaded {VesselCount} vessels from API for trip creation", Vessels.Count);
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Không thể tải danh sách tàu cá: {ex.Message}";
            _logger.LogError(ex, "Error loading vessels for create trip");
        }
        finally
        {
            IsLoading = false;
        }
    }

    [RelayCommand(CanExecute = nameof(CanSave))]
    private async Task SaveAsync()
    {
        if (!Validate())
            return;

        IsLoading = true;
        ErrorMessage = null;
        ValidationError = null;

        try
        {
            _logger.LogInformation("Creating new trip for vessel {VesselId}", SelectedVessel?.Id ?? "none");
            
            var command = new CreateTripCommand
            {
                VesselId = SelectedVessel!.Id,
                DepartureDate = DepartureDate.DateTime,  // Convert DateTimeOffset to DateTime
                ExpectedReturnDate = ExpectedReturnDate.DateTime,  // Convert DateTimeOffset to DateTime
                DeparturePort = DeparturePort,
                CrewIds = SelectedCrewIds.ToList()
            };

            var response = await _createTripHandler.Handle(command);

            if (response?.Data != null)
            {
                _logger.LogInformation("Trip created successfully: {TripCode}", response.Data.TripCode);

                await _dialogService.ShowInformationAsync(
                    "Thành công",
                    $"Đã tạo chuyến đi {response.Data.TripCode} thành công!"
                );

                _goBack();
            }
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Không thể tạo chuyến đi: {ex.Message}";
            _logger.LogError(ex, "Error creating trip");
        }
        finally
        {
            IsLoading = false;
        }
    }

    [RelayCommand]
    private void Cancel()
    {
        _goBack();
    }

    private bool CanSave()
    {
        return !IsLoading
            && SelectedVessel != null
            && !string.IsNullOrWhiteSpace(DeparturePort);
    }

    private bool Validate()
    {
        ValidationError = null;

        if (SelectedVessel == null)
        {
            ValidationError = "Vui lòng chọn tàu cá";
            return false;
        }

        if (string.IsNullOrWhiteSpace(DeparturePort))
        {
            ValidationError = "Vui lòng nhập cảng xuất bến";
            return false;
        }

        if (DepartureDate.Date < DateTimeOffset.Now.Date)
        {
            ValidationError = "Ngày xuất bến phải là hôm nay hoặc trong tương lai";
            return false;
        }

        if (ExpectedReturnDate <= DepartureDate)
        {
            ValidationError = "Ngày dự kiến về phải sau ngày xuất bến";
            return false;
        }

        return true;
    }

    partial void OnSelectedVesselChanged(VesselItem? value)
    {
        SaveCommand.NotifyCanExecuteChanged();
    }

    partial void OnDeparturePortChanged(string value)
    {
        SaveCommand.NotifyCanExecuteChanged();
    }
}

public class VesselItem
{
    public string Id { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public string RegistrationNumber { get; set; } = string.Empty;
    public string DisplayName { get; set; } = string.Empty;
}

public class CrewMemberItem
{
    public string Id { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public string Role { get; set; } = string.Empty;
    public bool IsSelected { get; set; }
}
