using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Interfaces.Services;
using QuanLyTauCa.Application.DTOs;
using QuanLyTauCa.Desktop.UI.Common.Services;
using System;
using System.Collections.ObjectModel;
using System.Threading;
using System.Threading.Tasks;
using System.Linq;
using System.Collections.Generic;

namespace QuanLyTauCa.Desktop.UI.Features.Vessels
{
    public partial class VesselListViewModel : ObservableObject
    {
        private readonly IVesselService _vesselService;
        private readonly INavigationService _navigationService;
        private readonly ILoggingService _logger;
        private readonly IDialogService _dialogService;

        [ObservableProperty]
        private ObservableCollection<VesselDto> _vessels = new();

        [ObservableProperty]
        private bool _isLoading;

        [ObservableProperty]
        [NotifyPropertyChangedFor(nameof(HasError))]
        private string _errorMessage = string.Empty;

        public bool HasError => !string.IsNullOrEmpty(ErrorMessage);

        // Pagination
        [ObservableProperty]
        private int _currentPage = 1;

        [ObservableProperty]
        private int _pageSize = 12;

        [ObservableProperty]
        private int _totalItems;

        [ObservableProperty]
        private int _totalPages;

        [ObservableProperty]
        [NotifyCanExecuteChangedFor(nameof(PreviousPageCommand))]
        private bool _hasPreviousPage;

        [ObservableProperty]
        [NotifyCanExecuteChangedFor(nameof(NextPageCommand))]
        private bool _hasNextPage;

        // Search & Filter
        [ObservableProperty]
        private string _searchText = string.Empty;

        [ObservableProperty]
        private string _selectedSort = "Mới cập nhật";

        // View Mode: true = Grid, false = List
        [ObservableProperty]
        private bool _isGridView = true; 

        public ObservableCollection<string> SortOptions { get; } = new()
        {
            "Mới tạo",  // Changed from "Mới cập nhật" to match createdAt
            "Tên tàu (A-Z)",
            "Số đăng ký",
            "Trạng thái"
        };

        // Permissions
        [ObservableProperty]
        private string _userRole = string.Empty;

        [ObservableProperty]
        private bool _canManageVessels;

        // Design-time constructor
        public VesselListViewModel()
        {
            _vesselService = null!;
            _navigationService = null!;
            _logger = null!;
            _dialogService = null!;
            CanManageVessels = true; // Default for design-time
        }

        public VesselListViewModel(
            IVesselService vesselService,
            INavigationService navigationService,
            ILoggingService logger,
            IDialogService dialogService)
        {
            _vesselService = vesselService;
            _navigationService = navigationService;
            _logger = logger;
            _dialogService = dialogService;
        }

        // --- Compatibility Methods ---

        public async Task InitializeAsync()
        {
            await LoadVesselsAsync();
        }

        public void SetCurrentUserRole(string role)
        {
            UserRole = role;
            CanManageVessels = role is "admin" or "government";
            _logger.LogInformation("VesselListViewModel role set to: {Role}, CanManageVessels: {CanManage}", role, CanManageVessels);
        }

        // -----------------------------

        [RelayCommand]
        private async Task LoadVesselsAsync()
        {
            if (IsLoading) return;

            try
            {
                IsLoading = true;
                ErrorMessage = string.Empty;

                // Map UI sort selection to API sort param
                string apiSortBy = SelectedSort switch
                {
                    "Tên tàu (A-Z)" => "vesselName",
                    "Số đăng ký" => "vesselCode",
                    "Trạng thái" => "status",
                    _ => "createdAt"  // Fixed: was "updatedAt" which API doesn't accept
                };
                string sortOrder = apiSortBy == "createdAt" ? "desc" : "asc";

                var result = await _vesselService.GetVesselsAsync(CurrentPage, PageSize, apiSortBy, sortOrder, SearchText, CancellationToken.None);

                Vessels.Clear();
                
                var data = result.Data ?? new List<VesselDto>();

                foreach (var vessel in data)
                {
                    Vessels.Add(vessel);
                }

                TotalItems = result.Pagination?.TotalCount ?? 0;
                TotalPages = result.Pagination?.TotalPages ?? 0;
                HasNextPage = result.Pagination?.HasNext ?? false;
                HasPreviousPage = result.Pagination?.HasPrevious ?? false;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to load vessels");
                ErrorMessage = "Không thể tải danh sách tàu. Vui lòng thử lại.";
            }
            finally
            {
                IsLoading = false;
            }
        }

        [RelayCommand]
        private async Task Search()
        {
            CurrentPage = 1; // Reset to first page on new search
            await LoadVesselsAsync();
        }

        [RelayCommand]
        private async Task NextPage()
        {
            if (HasNextPage)
            {
                CurrentPage++;
                await LoadVesselsAsync();
            }
        }

        [RelayCommand]
        private async Task PreviousPage()
        {
            if (HasPreviousPage)
            {
                CurrentPage--;
                await LoadVesselsAsync();
            }
        }

        [RelayCommand]
        private void ToggleViewMode()
        {
            IsGridView = !IsGridView;
        }

        [RelayCommand]
        private void AddNewVessel()
        {
            _logger.LogInformation("Navigating to add new vessel");
            _navigationService.NavigateToVesselDetail(null);
        }

        [RelayCommand]
        private void ViewDetails(VesselDto vessel)
        {
            if (vessel != null)
            {
                _logger.LogInformation("Navigating to vessel details for: {Id}", vessel.Id);
                _navigationService.NavigateToVesselDetail(vessel.Id);
            }
        }

        [RelayCommand]
        private async Task DeleteVessel(VesselDto vessel)
        {
            if (vessel == null) return;

            var confirmed = await _dialogService.ShowConfirmationAsync(
                "Xác nhận xóa",
                $"Bạn có chắc chắn muốn xóa tàu {vessel.VesselName} ({vessel.VesselCode}) không?");

            if (confirmed)
            {
                var success = await _vesselService.DeleteVesselAsync(vessel.Id, CancellationToken.None);
                if (success)
                {
                    await LoadVesselsAsync();
                }
                else
                {
                    // Show error dialog logic could go here
                }
            }
        }
    }
}