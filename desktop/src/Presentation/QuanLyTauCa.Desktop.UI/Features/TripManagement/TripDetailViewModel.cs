using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Features.Trips;
using QuanLyTauCa.Desktop.UI.Common.Services;
using QuanLyTauCa.Desktop.UI.Models;

namespace QuanLyTauCa.Desktop.UI.Features.TripManagement
{
    public partial class TripDetailViewModel : ObservableObject
    {
        private readonly IApiClient _apiClient;
        private readonly Action _goBack;
        private readonly ILoggingService _logger;
        private readonly IDialogService _dialogService;
        private readonly IAuthenticationService _authService;

        // Query/Command Handlers
        private readonly GetTripDetailQueryHandler _getTripDetailHandler;
        private readonly GetTripFishingLogsQueryHandler _getFishingLogsHandler;
        private readonly GetTripCrewQueryHandler _getCrewHandler;
        private readonly SubmitTripForApprovalCommandHandler _submitHandler;
        private readonly ApproveTripCommandHandler _approveHandler;
        private readonly RejectTripCommandHandler _rejectHandler;
        private readonly StartTripCommandHandler _startTripHandler;
        private readonly CompleteTripCommandHandler _completeTripHandler;

        [ObservableProperty]
        private TripModel? _trip;

        [ObservableProperty]
        private bool _isLoading;

        [ObservableProperty]
        private string? _errorMessage;

        /// <summary>
        /// Current user's role - extracted from JWT token
        /// </summary>
        [ObservableProperty]
        private string _currentUserRole = string.Empty;

        public ObservableCollection<FishingLogModel> FishingLogs { get; } = new();
        public ObservableCollection<CrewMemberModel> CrewMembers { get; } = new();

        // Role-based button visibility
        public bool IsGovernmentUser => CurrentUserRole == "government" || CurrentUserRole == "admin";
        public bool IsCaptainUser => CurrentUserRole == "captain";

        // Command CanExecute logic
        public bool CanSubmitForApproval => Trip != null && Trip.CanSubmitForApproval && IsCaptainUser;
        public bool CanApprove => Trip != null && Trip.CanApprove && IsGovernmentUser;
        public bool CanReject => Trip != null && Trip.CanReject && IsGovernmentUser;
        public bool CanStartTrip => Trip != null && Trip.Status == "approved" && IsCaptainUser && !IsLoading;
        public bool CanCompleteTrip => Trip != null && (Trip.Status == "in_progress" || Trip.Status == "returning") && IsCaptainUser && !IsLoading;

        public TripDetailViewModel(
            IApiClient apiClient,
            ILoggingService logger,
            IDialogService dialogService,
            IAuthenticationService authService,
            Action goBack)
        {
            _apiClient = apiClient;
            _logger = logger;
            _dialogService = dialogService;
            _authService = authService;
            _goBack = goBack;

            // Initialize handlers
            _getTripDetailHandler = new GetTripDetailQueryHandler(_apiClient);
            _getFishingLogsHandler = new GetTripFishingLogsQueryHandler(_apiClient);
            _getCrewHandler = new GetTripCrewQueryHandler(_apiClient);
            _submitHandler = new SubmitTripForApprovalCommandHandler(_apiClient);
            _approveHandler = new ApproveTripCommandHandler(_apiClient);
            _rejectHandler = new RejectTripCommandHandler(_apiClient);
            _startTripHandler = new StartTripCommandHandler(_apiClient);
            _completeTripHandler = new CompleteTripCommandHandler(_apiClient);

            // Load current user role from JWT
            _ = InitializeUserRoleAsync();
        }

        /// <summary>
        /// Initialize user role from authentication service
        /// </summary>
        private async Task InitializeUserRoleAsync()
        {
            try
            {
                var role = await _authService.GetCurrentUserRoleAsync();
                CurrentUserRole = role ?? "captain"; // Fallback to captain if role not found
                
                _logger.LogInformation("User role loaded: {Role}", CurrentUserRole);
                
                // Refresh button visibility
                OnPropertyChanged(nameof(IsGovernmentUser));
                OnPropertyChanged(nameof(IsCaptainUser));
                OnPropertyChanged(nameof(CanSubmitForApproval));
                OnPropertyChanged(nameof(CanApprove));
                OnPropertyChanged(nameof(CanReject));
                OnPropertyChanged(nameof(CanStartTrip));
                OnPropertyChanged(nameof(CanCompleteTrip));
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error loading user role");
                CurrentUserRole = "captain"; // Fallback
            }
        }

        /// <summary>
        /// Load trip details and fishing logs from API
        /// </summary>
        public async Task LoadTripAsync(string tripId)
        {
            IsLoading = true;
            ErrorMessage = null;

            try
            {
                _logger.LogInformation("Loading trip detail for {TripId}", tripId);

                // Load trip details
                var tripResponse = await _getTripDetailHandler.Handle(
                    new GetTripDetailQuery(tripId)
                );

                if (tripResponse?.Data != null)
                {
                    var apiTrip = tripResponse.Data;
                    
                    Trip = new TripModel
                    {
                        Id = apiTrip.Id,
                        TripCode = apiTrip.TripCode ?? "N/A",
                        VesselId = apiTrip.Vessel?.Id ?? string.Empty,
                        VesselName = apiTrip.Vessel?.Name ?? "N/A",
                        VesselNumber = apiTrip.Vessel?.VesselCode ?? "N/A",
                        CaptainName = "N/A", // TODO: Get from crew where role == captain
                        DepartureDate = apiTrip.DepartureDate,
                        ReturnDate = apiTrip.ReturnDate,
                        ExpectedReturnDate = apiTrip.ExpectedReturnDate,
                        DeparturePort = apiTrip.DeparturePort ?? "N/A",
                        ArrivalPort = apiTrip.ArrivalPort ?? "",
                        Status = apiTrip.Status ?? "planned",
                        ApprovalStatus = apiTrip.ApprovalStatus,
                        RejectionReason = null, // TODO: Add to API response
                        ApprovalNotes = apiTrip.ApprovalNotes,
                        ApprovedBy = apiTrip.ApprovedBy,
                        RejectedBy = null, // TODO: Add to API response
                        ApprovedAt = apiTrip.ApprovedAt,
                        RejectedAt = null, // TODO: Add to API response
                        CrewCount = apiTrip.Crew?.Count ?? 0,
                        TotalCatch = apiTrip.TotalCatch ?? 0
                    };

                    _logger.LogInformation("✅ Trip loaded: {TripCode}, Status: {Status}, Approval: {Approval}",
                        Trip.TripCode, Trip.Status, Trip.ApprovalStatus);

                    // Load fishing logs
                    await LoadFishingLogsAsync(tripId);

                    // Calculate total catch from fishing logs
                    if (FishingLogs.Any())
                    {
                        Trip.TotalCatch = FishingLogs.Sum(log => log.CatchWeightKg);
                    }

                    // Load crew members from API
                    await LoadCrewMembersAsync(tripId);
                }
                else
                {
                    ErrorMessage = "Không tìm thấy thông tin chuyến đi";
                    _logger.LogWarning("Trip not found: {TripId}", tripId);
                }
            }
            catch (Exception ex)
            {
                ErrorMessage = $"Lỗi tải dữ liệu: {ex.Message}";
                _logger.LogError(ex, "Error loading trip {TripId}", tripId);
            }
            finally
            {
                IsLoading = false;
            }
        }

        /// <summary>
        /// Load fishing logs for the trip
        /// </summary>
        private async Task LoadFishingLogsAsync(string tripId)
        {
            try
            {
                _logger.LogInformation("Loading fishing logs for trip {TripId}", tripId);

                var logsResponse = await _getFishingLogsHandler.Handle(
                    new GetTripFishingLogsQuery(tripId)
                );

                FishingLogs.Clear();

                if (logsResponse?.Data != null)
                {
                    foreach (var apiLog in logsResponse.Data)
                    {
                        FishingLogs.Add(new FishingLogModel
                        {
                            Id = apiLog.Id,
                            TripId = apiLog.TripId,
                            LogTime = apiLog.CatchTime,
                            Latitude = 0, // TODO: Parse from Geom WKT
                            Longitude = 0, // TODO: Parse from Geom WKT
                            SpeciesCode = apiLog.Species.FirstOrDefault()?.SpeciesCode ?? "OTH",
                            CatchWeightKg = apiLog.TotalWeight,
                            FishingMethod = apiLog.GearType,
                            Notes = apiLog.Notes,
                            DepthMeters = null, // Not in API
                            WaterTemperatureC = null, // Not in API
                            PhotoUrl = apiLog.PhotoUrl,
                            CreatedAt = apiLog.CreatedAt
                        });
                    }

                    _logger.LogInformation("✅ Loaded {Count} fishing logs", FishingLogs.Count);
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error loading fishing logs for trip {TripId}", tripId);
                // Don't fail the entire screen if fishing logs fail
            }
        }

        /// <summary>
        /// Load crew members from API
        /// </summary>
        private async Task LoadCrewMembersAsync(string tripId)
        {
            try
            {
                _logger.LogInformation("Loading crew members for trip {TripId}", tripId);

                var crewResponse = await _getCrewHandler.Handle(
                    new GetTripCrewQuery(tripId)
                );

                CrewMembers.Clear();

                if (crewResponse?.Data != null)
                {
                    foreach (var assignment in crewResponse.Data)
                    {
                        CrewMembers.Add(new CrewMemberModel
                        {
                            Id = assignment.Crew.Id,
                            FullName = assignment.Crew.FullName,
                            Role = assignment.Role ?? assignment.Crew.RoleOnVessel ?? "Thuyền viên",
                            JoinDate = assignment.JoinDate,
                            LeaveDate = assignment.LeaveDate,
                            Phone = assignment.Crew.Phone,
                            CitizenId = assignment.Crew.CitizenId
                        });
                    }

                    _logger.LogInformation("✅ Loaded {Count} crew members", CrewMembers.Count);
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error loading crew members for trip {TripId}", tripId);
                // Don't fail the entire screen if crew loading fails
            }
        }

        /// <summary>
        /// Submit trip for approval (Captain only)
        /// </summary>
        [RelayCommand(CanExecute = nameof(CanSubmitForApproval))]
        private async Task SubmitForApprovalAsync()
        {
            if (Trip == null) return;

            IsLoading = true;
            ErrorMessage = null;

            try
            {
                _logger.LogInformation("Submitting trip {TripId} for approval", Trip.Id);

                var response = await _submitHandler.Handle(
                    new SubmitTripForApprovalCommand(Trip.Id)
                );

                if (response?.Data != null)
                {
                    // Update local trip with new approval status
                    Trip.ApprovalStatus = response.Data.ApprovalStatus;
                    Trip.Status = response.Data.Status;
                    
                    _logger.LogInformation("✅ Trip submitted for approval successfully");
                    
                    // Refresh button states
                    SubmitForApprovalCommand.NotifyCanExecuteChanged();
                }
            }
            catch (Exception ex)
            {
                ErrorMessage = $"Lỗi nộp chuyến đi: {ex.Message}";
                _logger.LogError(ex, "Error submitting trip {TripId}", Trip.Id);
            }
            finally
            {
                IsLoading = false;
            }
        }

        /// <summary>
        /// Approve trip (Government only)
        /// </summary>
        [RelayCommand(CanExecute = nameof(CanApprove))]
        private async Task ApproveAsync()
        {
            if (Trip == null) return;

            // Show dialog to enter optional approval notes
            var approvalNotes = await _dialogService.ShowInputDialogAsync(
                title: "Phê duyệt chuyến đi",
                message: $"Xác nhận phê duyệt chuyến đi {Trip.TripCode}?",
                placeholder: "Nhập ghi chú phê duyệt (không bắt buộc)...",
                isRequired: false,
                maxLength: 500
            );

            // User cancelled
            if (approvalNotes == null)
                return;

            IsLoading = true;
            ErrorMessage = null;

            try
            {
                _logger.LogInformation("Approving trip {TripId}", Trip.Id);

                await _approveHandler.Handle(
                    new ApproveTripCommand(Trip.Id, approvalNotes)
                );

                // Reload trip to get updated status
                await LoadTripAsync(Trip.Id);

                _logger.LogInformation("✅ Trip approved successfully");
            }
            catch (Exception ex)
            {
                ErrorMessage = $"Lỗi phê duyệt chuyến đi: {ex.Message}";
                _logger.LogError(ex, "Error approving trip {TripId}", Trip.Id);
            }
            finally
            {
                IsLoading = false;
            }
        }

        /// <summary>
        /// Reject trip (Government only)
        /// </summary>
        [RelayCommand(CanExecute = nameof(CanReject))]
        private async Task RejectAsync()
        {
            if (Trip == null) return;

            // Show dialog to enter REQUIRED rejection reason
            var rejectionReason = await _dialogService.ShowInputDialogAsync(
                title: "Từ chối chuyến đi",
                message: $"Vui lòng nhập lý do từ chối chuyến đi {Trip.TripCode}",
                placeholder: "Nhập lý do từ chối (bắt buộc)...",
                isRequired: true,
                maxLength: 500
            );

            // User cancelled or validation failed
            if (string.IsNullOrWhiteSpace(rejectionReason))
                return;

            IsLoading = true;
            ErrorMessage = null;

            try
            {
                _logger.LogInformation("Rejecting trip {TripId} with reason: {Reason}",
                    Trip.Id, rejectionReason);

                await _rejectHandler.Handle(
                    new RejectTripCommand(Trip.Id, rejectionReason)
                );

                // Reload trip to get updated status
                await LoadTripAsync(Trip.Id);

                _logger.LogInformation("✅ Trip rejected successfully");
            }
            catch (Exception ex)
            {
                ErrorMessage = $"Lỗi từ chối chuyến đi: {ex.Message}";
                _logger.LogError(ex, "Error rejecting trip {TripId}", Trip.Id);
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

        /// <summary>
        /// Start trip (Captain only)
        /// </summary>
        [RelayCommand(CanExecute = nameof(CanStartTrip))]
        private async Task StartTripAsync()
        {
            if (Trip == null) return;

            IsLoading = true;
            ErrorMessage = null;

            try
            {
                _logger.LogInformation("Starting trip {TripId}", Trip.Id);

                var response = await _startTripHandler.Handle(
                    new StartTripCommand(Trip.Id)
                );

                if (response?.Data != null)
                {
                    // Update local trip status
                    Trip.Status = response.Data.Status;
                    
                    _logger.LogInformation("✅ Trip started successfully");

                    await _dialogService.ShowInformationAsync(
                        "Thành công",
                        $"Chuyến đi {Trip.TripCode} đã bắt đầu!"
                    );

                    // Refresh button states
                    OnPropertyChanged(nameof(CanStartTrip));
                    OnPropertyChanged(nameof(CanCompleteTrip));
                    StartTripCommand.NotifyCanExecuteChanged();
                    CompleteTripCommand.NotifyCanExecuteChanged();

                    // Navigate back to trigger parent refresh
                    _goBack?.Invoke();
                }
            }
            catch (Exception ex)
            {
                ErrorMessage = $"Lỗi bắt đầu chuyến đi: {ex.Message}";
                _logger.LogError(ex, "Error starting trip {TripId}", Trip.Id);
            }
            finally
            {
                IsLoading = false;
            }
        }

        /// <summary>
        /// Complete trip (Captain only)
        /// </summary>
        [RelayCommand(CanExecute = nameof(CanCompleteTrip))]
        private async Task CompleteTripAsync()
        {
            if (Trip == null) return;

            // Show confirmation dialog
            var confirmed = await _dialogService.ShowConfirmationAsync(
                "Xác nhận",
                $"Bạn có chắc muốn hoàn thành chuyến đi {Trip.TripCode}?"
            );

            if (!confirmed) return;

            IsLoading = true;
            ErrorMessage = null;

            try
            {
                _logger.LogInformation("Completing trip {TripId}", Trip.Id);

                var response = await _completeTripHandler.Handle(
                    new CompleteTripCommand(Trip.Id)
                );

                if (response?.Data != null)
                {
                    // Update local trip status
                    Trip.Status = response.Data.Status;
                    Trip.ReturnDate = response.Data.ReturnDate;
                    
                    _logger.LogInformation("✅ Trip completed successfully");

                    await _dialogService.ShowInformationAsync(
                        "Thành công",
                        $"Chuyến đi {Trip.TripCode} đã hoàn thành!"
                    );

                    // Refresh button states
                    OnPropertyChanged(nameof(CanStartTrip));
                    OnPropertyChanged(nameof(CanCompleteTrip));
                    StartTripCommand.NotifyCanExecuteChanged();
                    CompleteTripCommand.NotifyCanExecuteChanged();

                    // Navigate back to trigger parent refresh
                    _goBack?.Invoke();
                }
            }
            catch (Exception ex)
            {
                ErrorMessage = $"Lỗi hoàn thành chuyến đi: {ex.Message}";
                _logger.LogError(ex, "Error completing trip {TripId}", Trip.Id);
            }
            finally
            {
                IsLoading = false;
            }
        }

        [RelayCommand]
        private void AddCatchLog()
        {
            // Note: Fishing logs are created from mobile app, not desktop
            // Desktop should be read-only for fishing logs
            ErrorMessage = "Nhật ký khai thác chỉ được tạo từ ứng dụng di động";
        }
    }
}
