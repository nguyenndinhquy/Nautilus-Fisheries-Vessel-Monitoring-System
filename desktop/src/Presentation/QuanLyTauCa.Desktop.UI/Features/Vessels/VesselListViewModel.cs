using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Collections.Specialized;
using System.Diagnostics;
using System.Linq;
using System.Reactive;
using System.Reactive.Linq;
using System.Threading;
using System.Threading.Tasks;
using Avalonia.Controls;
using Avalonia.Threading;
using ReactiveUI;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Desktop.UI.Common.ViewModels;
using QuanLyTauCa.Desktop.UI.Models;

namespace QuanLyTauCa.Desktop.UI.Features.Vessels
{
    public class VesselListViewModel : ViewModelBase
    {
        private readonly IApiClient _apiClient;
        private readonly ILoggingService _logging;
        private readonly Action<string>? _navigateToVesselDetail;
        private readonly Action? _navigateToCreateVessel;
        private readonly Action<string>? _navigateToEditVessel;
        private readonly Func<VesselModel, Task>? _deleteVesselHandler;
        private readonly ObservableCollection<int> _pageNumbers = new();
        private int _loadInProgressFlag;
        private bool _isInitialized;
        private bool _isInitializing;

        // Collections
    private ObservableCollection<VesselModel> _vessels = new();

        // Filter/Search Properties
        private string _searchQuery = string.Empty;
        private string _selectedStatus = "ALL";
        private string _selectedVesselType = "ALL";

        // Pagination Properties
        private int _currentPage = 1;
        private int _totalPages = 1;
        private int _totalItems = 0;
        private int _itemsPerPage = 10;

        // Sorting Properties
        private string _sortColumn = "name";
        private string _sortDirection = "asc";

        // UI State Properties
        private bool _isLoading = false;
        private string _errorMessage = string.Empty;
        private bool _hasError = false;
        private string _currentUserRole = string.Empty;
        private bool _isAdmin;

        // Dropdown Options
        public ObservableCollection<string> StatusOptions { get; } = new()
        {
            "ALL",
            "ACTIVE",
            "MAINTENANCE",
            "INACTIVE",
            "DECOMMISSIONED"
        };

        public ObservableCollection<string> VesselTypeOptions { get; } = new()
        {
            "ALL",
            "Lưới Kéo",
            "Lưới Vây",
            "Câu",
            "Khác"
        };

        public ObservableCollection<int> ItemsPerPageOptions { get; } = new()
        {
            10, 25, 50, 100
        };

        public ReadOnlyObservableCollection<int> PageNumbers { get; }
        public VesselListViewModel(
            IApiClient apiClient,
            ILoggingService logging,
            Action<string>? navigateToVesselDetail = null,
            Action? navigateToCreateVessel = null,
            Action<string>? navigateToEditVessel = null,
            Func<VesselModel, Task>? deleteVesselHandler = null)
        {
            _apiClient = apiClient ?? throw new ArgumentNullException(nameof(apiClient));
            _logging = logging ?? throw new ArgumentNullException(nameof(logging));
            _navigateToVesselDetail = navigateToVesselDetail;
            _navigateToCreateVessel = navigateToCreateVessel;
            _navigateToEditVessel = navigateToEditVessel;
            _deleteVesselHandler = deleteVesselHandler;

            _vessels.CollectionChanged += OnVesselsCollectionChanged;
            PageNumbers = new ReadOnlyObservableCollection<int>(_pageNumbers);
            UpdatePaginationNumbers();

            // Setup commands
            LoadVesselsCommand = ReactiveCommand.CreateFromTask(LoadVesselsAsync, outputScheduler: RxApp.MainThreadScheduler);
            RefreshCommand = ReactiveCommand.CreateFromTask(RefreshAsync, outputScheduler: RxApp.MainThreadScheduler);
            ViewDetailsCommand = ReactiveCommand.Create<VesselModel>(ViewDetails, outputScheduler: RxApp.MainThreadScheduler);

            var adminAccess = this.WhenAnyValue(x => x.IsAdmin)
                .ObserveOn(RxApp.MainThreadScheduler);
            AddNewVesselCommand = ReactiveCommand.Create(AddNewVessel, adminAccess, outputScheduler: RxApp.MainThreadScheduler);
            EditVesselCommand = ReactiveCommand.Create<VesselModel>(EditVessel, adminAccess, outputScheduler: RxApp.MainThreadScheduler);
            DeleteVesselCommand = ReactiveCommand.CreateFromTask<VesselModel>(DeleteVesselAsync, adminAccess, outputScheduler: RxApp.MainThreadScheduler);

            var canGoNext = this.WhenAnyValue(x => x.CanGoToNextPage)
                .DistinctUntilChanged()
                .ObserveOn(RxApp.MainThreadScheduler);
            var canGoPrevious = this.WhenAnyValue(x => x.CanGoToPreviousPage)
                .DistinctUntilChanged()
                .ObserveOn(RxApp.MainThreadScheduler);

            NextPageCommand = ReactiveCommand.CreateFromTask(NextPageAsync, canGoNext, RxApp.MainThreadScheduler);
            PreviousPageCommand = ReactiveCommand.CreateFromTask(PreviousPageAsync, canGoPrevious, RxApp.MainThreadScheduler);
            GoToPageCommand = ReactiveCommand.CreateFromTask<int>(GoToPageAsync, outputScheduler: RxApp.MainThreadScheduler);
            SortByCommand = ReactiveCommand.CreateFromTask<string>(SortByAsync, outputScheduler: RxApp.MainThreadScheduler);

            // Setup reactive search (debounce 500ms)
            this.WhenAnyValue(x => x.SearchQuery)
                .Skip(1)
                .Throttle(TimeSpan.FromMilliseconds(500))
                .ObserveOn(RxApp.MainThreadScheduler)
                .Subscribe(async _ => 
                {
                    if (!_isInitialized && !_isInitializing)
                    {
                        _logging.LogDebug("Search debounce skipped because view model not initialized");
                        return;
                    }
                    await Dispatcher.UIThread.InvokeAsync(() => CurrentPage = 1); // Reset to first page on search
                    await LoadVesselsAsync();
                });

            // Setup reactive filter
            this.WhenAnyValue(
                x => x.SelectedStatus,
                x => x.SelectedVesselType,
                x => x.ItemsPerPage)
                .Skip(1) // Skip initial values
                .ObserveOn(RxApp.MainThreadScheduler) // Ensure UI thread
                .Subscribe(async _ => 
                {
                    if (!_isInitialized && !_isInitializing)
                    {
                        _logging.LogDebug("Filter change skipped because view model not initialized");
                        return;
                    }
                    await Dispatcher.UIThread.InvokeAsync(() => CurrentPage = 1); // Reset to first page on filter change
                    await LoadVesselsAsync();
                });
        }

        #region Properties

        public ObservableCollection<VesselModel> Vessels
        {
            get => _vessels;
            private set => this.RaiseAndSetIfChanged(ref _vessels, value);
        }

        public string SearchQuery
        {
            get => _searchQuery;
            set => this.RaiseAndSetIfChanged(ref _searchQuery, value);
        }

        public string SelectedStatus
        {
            get => _selectedStatus;
            set => this.RaiseAndSetIfChanged(ref _selectedStatus, value);
        }

        public string SelectedVesselType
        {
            get => _selectedVesselType;
            set => this.RaiseAndSetIfChanged(ref _selectedVesselType, value);
        }

        public int CurrentPage
        {
            get => _currentPage;
            set
            {
                this.RaiseAndSetIfChanged(ref _currentPage, value);
                this.RaisePropertyChanged(nameof(PaginationText));
                this.RaisePropertyChanged(nameof(CanGoToPreviousPage));
                this.RaisePropertyChanged(nameof(CanGoToNextPage));
                UpdatePaginationNumbers();
            }
        }

        public int TotalPages
        {
            get => _totalPages;
            set
            {
                this.RaiseAndSetIfChanged(ref _totalPages, value);
                this.RaisePropertyChanged(nameof(CanGoToNextPage));
                UpdatePaginationNumbers();
            }
        }

        public int TotalItems
        {
            get => _totalItems;
            set
            {
                this.RaiseAndSetIfChanged(ref _totalItems, value);
                this.RaisePropertyChanged(nameof(PaginationText));
                this.RaisePropertyChanged(nameof(HasNoData));
                this.RaisePropertyChanged(nameof(ShowTable));
            }
        }

        public int ItemsPerPage
        {
            get => _itemsPerPage;
            set
            {
                this.RaiseAndSetIfChanged(ref _itemsPerPage, value);
                this.RaisePropertyChanged(nameof(PaginationText));
            }
        }

        public string SortColumn
        {
            get => _sortColumn;
            set => this.RaiseAndSetIfChanged(ref _sortColumn, value);
        }

        public string SortDirection
        {
            get => _sortDirection;
            set => this.RaiseAndSetIfChanged(ref _sortDirection, value);
        }

        public string CurrentUserRole
        {
            get => _currentUserRole;
            private set => this.RaiseAndSetIfChanged(ref _currentUserRole, value);
        }

        public bool IsAdmin
        {
            get => _isAdmin;
            private set => this.RaiseAndSetIfChanged(ref _isAdmin, value);
        }

        public new bool IsLoading
        {
            get => _isLoading;
            set
            {
                this.RaiseAndSetIfChanged(ref _isLoading, value);
                this.RaisePropertyChanged(nameof(CanGoToPreviousPage));
                this.RaisePropertyChanged(nameof(CanGoToNextPage));
                this.RaisePropertyChanged(nameof(HasNoData));
                this.RaisePropertyChanged(nameof(ShowTable));
            }
        }

        public new string ErrorMessage
        {
            get => _errorMessage;
            set => this.RaiseAndSetIfChanged(ref _errorMessage, value);
        }

        public bool HasError
        {
            get => _hasError;
            set
            {
                this.RaiseAndSetIfChanged(ref _hasError, value);
                this.RaisePropertyChanged(nameof(HasNoData));
                this.RaisePropertyChanged(nameof(ShowTable));
            }
        }

        // Computed properties
        public string PaginationText
        {
            get
            {
                if (TotalItems == 0)
                    return "Không có tàu nào";
                    
                var startItem = (CurrentPage - 1) * ItemsPerPage + 1;
                var endItem = Math.Min(CurrentPage * ItemsPerPage, TotalItems);
                return $"Hiển thị {startItem}-{endItem} của {TotalItems} tàu";
            }
        }

        public bool CanGoToPreviousPage => CurrentPage > 1 && !IsLoading;
        public bool CanGoToNextPage => CurrentPage < TotalPages && !IsLoading;

    public bool HasNoData => !IsLoading && !HasError && Vessels.Count == 0;
    public bool ShowTable => !IsLoading && !HasError && Vessels.Count > 0;

        #endregion

        #region Commands

        public ReactiveCommand<Unit, Unit> LoadVesselsCommand { get; }
        public ReactiveCommand<Unit, Unit> RefreshCommand { get; }
    public ReactiveCommand<Unit, Unit> AddNewVesselCommand { get; }
        public ReactiveCommand<VesselModel, Unit> ViewDetailsCommand { get; }
    public ReactiveCommand<VesselModel, Unit> EditVesselCommand { get; }
    public ReactiveCommand<VesselModel, Unit> DeleteVesselCommand { get; }
        public ReactiveCommand<Unit, Unit> NextPageCommand { get; }
        public ReactiveCommand<Unit, Unit> PreviousPageCommand { get; }
        public ReactiveCommand<int, Unit> GoToPageCommand { get; }
    public ReactiveCommand<string, Unit> SortByCommand { get; }

        #endregion

        public async Task InitializeAsync()
        {
            Debug.WriteLine($"[VesselListViewModel] InitializeAsync called - Initialized={_isInitialized}, Initializing={_isInitializing}");
            _logging.LogInformation("[DEBUG] InitializeAsync called - Initialized={Initialized}, Initializing={Initializing}", _isInitialized, _isInitializing);

            if (_isInitialized || _isInitializing)
            {
                Debug.WriteLine($"[VesselListViewModel] InitializeAsync skipped (already initialized or initializing)");
                _logging.LogDebug("[DEBUG] InitializeAsync skipped (already initialized or initializing)");
                return;
            }

            _isInitializing = true;
            Debug.WriteLine($"[VesselListViewModel] Starting initialization");
            _logging.LogInformation("[DEBUG] Starting VesselListViewModel initialization");

            try
            {
                Debug.WriteLine($"[VesselListViewModel] Calling LoadVesselsAsync");
                _logging.LogInformation("[DEBUG] Calling LoadVesselsAsync from InitializeAsync");
                await LoadVesselsAsync();
                Debug.WriteLine($"[VesselListViewModel] LoadVesselsAsync completed");
                _logging.LogInformation("[DEBUG] LoadVesselsAsync completed");
            }
            catch (Exception ex)
            {
                Debug.WriteLine($"[VesselListViewModel] Exception during initialization: {ex.Message}");
                _logging.LogError(ex, "[DEBUG] Exception during initialization: {Message}", ex.Message);
                throw;
            }
            finally
            {
                _isInitializing = false;
                _isInitialized = true;
                Debug.WriteLine($"[VesselListViewModel] Initialization complete - Initialized={_isInitialized}");
                _logging.LogInformation("[DEBUG] Initialization complete - Initialized={Initialized}", _isInitialized);
            }
        }

        #region Methods

        private async Task LoadVesselsAsync()
        {
            Debug.WriteLine($"[VesselListViewModel] LoadVesselsAsync called - Initialized={_isInitialized}, Initializing={_isInitializing}");

            if (!_isInitialized && !_isInitializing)
            {
                Debug.WriteLine($"[VesselListViewModel] LoadVesselsAsync skipped - not initialized");
                _logging.LogDebug("LoadVesselsAsync skipped because view model not initialized");
                return;
            }

            if (Interlocked.CompareExchange(ref _loadInProgressFlag, 1, 0) != 0)
            {
                Debug.WriteLine($"[VesselListViewModel] LoadVesselsAsync skipped - already loading");
                _logging.LogDebug("LoadVesselsAsync skipped because a load operation is already running");
                return;
            }

            try
            {
                Debug.WriteLine($"[VesselListViewModel] === START LoadVesselsAsync ===");
                _logging.LogInformation("=== START LoadVesselsAsync ===");
                Debug.WriteLine($"[VesselListViewModel] Initial state - Vessels count: {_vessels.Count}, IsLoading: {_isLoading}, HasError: {_hasError}");
                _logging.LogInformation("[DEBUG] Initial state - Vessels count: {Count}, IsLoading: {IsLoading}, HasError: {HasError}", 
                    _vessels.Count, _isLoading, _hasError);

                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    IsLoading = true;
                    HasError = false;
                    ErrorMessage = string.Empty;
                    _logging.LogInformation("[DEBUG] State after setting IsLoading=true: IsLoading={IsLoading}, ShowTable={ShowTable}, HasNoData={HasNoData}", 
                        IsLoading, ShowTable, HasNoData);
                });

                var queryParams = new
                {
                    page = CurrentPage,
                    limit = ItemsPerPage,
                    search = string.IsNullOrWhiteSpace(SearchQuery) ? null : SearchQuery,
                    status = SelectedStatus == "ALL" ? null : SelectedStatus,
                    vesselType = SelectedVesselType == "ALL" ? null : SelectedVesselType,
                    sortBy = SortColumn,
                    sortOrder = SortDirection
                };

                _logging.LogInformation("[DEBUG] Query params: page={Page}, limit={Limit}, search={Search}, status={Status}, vesselType={VesselType}, sortBy={SortBy}, sortOrder={SortOrder}",
                    queryParams.page, queryParams.limit, queryParams.search ?? "null", 
                    queryParams.status ?? "null", queryParams.vesselType ?? "null", 
                    queryParams.sortBy, queryParams.sortOrder);

                Debug.WriteLine($"[VesselListViewModel] About to call GetVesselsAsync");

                VesselApiResponse? response = null;
                try
                {
                    response = await _apiClient.GetVesselsAsync<VesselApiResponse>(queryParams);
                    Debug.WriteLine($"[VesselListViewModel] API call returned - response={response}, type={response?.GetType().Name ?? "null"}");
                    _logging.LogInformation("[DEBUG] API call completed - response type: {Type}", response?.GetType().Name ?? "null");
                }
                catch (Exception apiEx)
                {
                    Debug.WriteLine($"[VesselListViewModel] API call EXCEPTION: {apiEx.GetType().Name} - {apiEx.Message}");
                    _logging.LogError(apiEx, "[DEBUG] Exception during API call: {Message}", apiEx.Message);
                    throw;
                }

                Debug.WriteLine($"[VesselListViewModel] Response check: Success={response?.Success}, DataNull={response?.Data == null}, VesselsNull={response?.Data?.Vessels == null}");
                _logging.LogInformation("[DEBUG] Response received: Success={Success}, ResponseNull={ResponseNull}, DataNull={DataNull}, VesselsNull={VesselsNull}", 
                    response?.Success ?? false,
                    response == null,
                    response?.Data == null,
                    response?.Data?.Vessels == null);

                Debug.WriteLine($"[VesselListViewModel] About to check if condition: response.Success={response?.Success}, response.Data != null={response?.Data != null}");

                if (response?.Success == true && response.Data != null)
                {
                    Debug.WriteLine($"[VesselListViewModel] ✓ ENTERING if block - processing data");
                }
                else
                {
                    Debug.WriteLine($"[VesselListViewModel] ✗ ENTERING else block - no data");
                }

                if (response?.Success == true && response.Data != null)
                {
                    Debug.WriteLine($"[VesselListViewModel] ✓ INSIDE if block");
                    var vesselList = response.Data.Vessels ?? new List<VesselModel>();
                    var pagination = response.Data.Pagination;

                    Debug.WriteLine($"[VesselListViewModel] vesselList count: {vesselList.Count}");

                    _logging.LogInformation("[DEBUG] Processing vessels - count: {VesselCount}, Pagination info: CurrentPage={CurrentPage}, TotalItems={TotalItems}, TotalPages={TotalPages}, ItemsPerPage={ItemsPerPage}", 
                        vesselList.Count, 
                        pagination?.CurrentPage ?? 0, 
                        pagination?.TotalItems ?? 0,
                        pagination?.TotalPages ?? 0,
                        pagination?.ItemsPerPage ?? 0);

                    // Log details of first few vessels
                    for (int i = 0; i < Math.Min(3, vesselList.Count); i++)
                    {
                        var v = vesselList[i];
                        _logging.LogInformation("[DEBUG] Vessel {Index}: Id={Id}, Registration={Registration}, Name={Name}, Type={Type}, Status={Status}",
                            i, v.Id ?? "(null)", v.RegistrationNumber ?? "(null)", v.Name ?? "(null)", 
                            v.VesselType ?? "(null)", v.Status ?? "(null)");
                    }

                    // Pre-calculate display index to avoid repeated UI thread work
                    var pageSize = pagination?.ItemsPerPage ?? ItemsPerPage;
                    var startIndex = ((pagination?.CurrentPage ?? CurrentPage) - 1) * pageSize;
                    for (var i = 0; i < vesselList.Count; i++)
                    {
                        vesselList[i].DisplayIndex = startIndex + i + 1;
                    }

                    _logging.LogInformation("[DEBUG] Before ReplaceVesselCollection - _vessels count: {Count}", _vessels.Count);
                    Debug.WriteLine($"[VesselListViewModel] About to call RunOnUiThreadAsync with {vesselList.Count} vessels");

                    await RunOnUiThreadAsync(() =>
                    {
                        Debug.WriteLine($"[VesselListViewModel] Inside UI thread callback");
                        _logging.LogInformation("[DEBUG] Inside UI thread - before ReplaceVesselCollection");
                        
                        // Set IsLoading=false BEFORE updating collection so ShowTable computes correctly
                        IsLoading = false;
                        Debug.WriteLine($"[VesselListViewModel] Set IsLoading=false before ReplaceVesselCollection");
                        
                        ReplaceVesselCollection(vesselList);
                        Debug.WriteLine($"[VesselListViewModel] After ReplaceVesselCollection - _vessels count: {_vessels.Count}");
                        _logging.LogInformation("[DEBUG] After ReplaceVesselCollection - _vessels count: {Count}", _vessels.Count);

                        if (pagination != null)
                        {
                            _logging.LogInformation("[DEBUG] Setting pagination from API response");
                            ItemsPerPage = pagination.ItemsPerPage;
                            TotalPages = pagination.TotalPages;
                            TotalItems = pagination.TotalItems;
                            CurrentPage = pagination.CurrentPage;
                        }
                        else
                        {
                            _logging.LogInformation("[DEBUG] No pagination in response, calculating manually");
                            TotalItems = vesselList.Count;
                            TotalPages = Math.Max(1, (int)Math.Ceiling(vesselList.Count / (double)ItemsPerPage));
                        }

                        _logging.LogInformation("[DEBUG] Final state after loading: Vessels count={Count}, TotalItems={Total}, TotalPages={Pages}, ShowTable={Show}, HasNoData={HasNo}, IsLoading={Loading}, HasError={Error}", 
                            _vessels.Count, TotalItems, TotalPages, ShowTable, HasNoData, IsLoading, HasError);

                        this.RaisePropertyChanged(nameof(HasNoData));
                        this.RaisePropertyChanged(nameof(ShowTable));
                    });

                    _logging.LogInformation("Successfully loaded {Count} vessels", vesselList.Count);
                }
                else
                {
                    var message = response?.Message ?? "Không thể tải danh sách tàu. Vui lòng thử lại sau.";
                    _logging.LogWarning(
                        "[DEBUG] Failed to load vessels: Success={Success}, DataNull={DataNull}, Message={Message}",
                        response?.Success ?? false,
                        response?.Data == null,
                        message);

                    await RunOnUiThreadAsync(() =>
                    {
                        HasError = true;
                        ErrorMessage = message;
                        _vessels.Clear();
                        _logging.LogInformation("[DEBUG] Error state set: HasError={Error}, Message={Message}, Vessels count={Count}", HasError, ErrorMessage, _vessels.Count);
                    });
                }
            }
            catch (UnauthorizedAccessException ex)
            {
                _logging.LogError(ex, "[DEBUG] Unauthorized access while loading vessels");

                await RunOnUiThreadAsync(() =>
                {
                    _vessels.Clear();
                    HasError = true;
                    ErrorMessage = "Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.";
                });
            }
            catch (Exception ex)
            {
                Debug.WriteLine($"[VesselListViewModel] EXCEPTION in LoadVesselsAsync: {ex.GetType().Name} - {ex.Message}");
                Debug.WriteLine($"[VesselListViewModel] Stack trace: {ex.StackTrace}");
                _logging.LogError(ex, "[DEBUG] Unexpected error while loading vessels: {ExceptionType} - {Message}", ex.GetType().Name, ex.Message);
                _logging.LogError(ex, "[DEBUG] Stack trace: {StackTrace}", ex.StackTrace);

                await RunOnUiThreadAsync(() =>
                {
                    _vessels.Clear();
                    HasError = true;
                    ErrorMessage = $"Lỗi: {ex.Message}";
                    Debug.WriteLine($"[VesselListViewModel] Exception error state set - HasError=true");
                    _logging.LogInformation("[DEBUG] Exception error state set");
                });
            }
            finally
            {
                Debug.WriteLine($"[VesselListViewModel] === FINALLY block - cleaning up ===");
                await RunOnUiThreadAsync(() =>
                {
                    // Only set IsLoading=false if not already set (for error cases)
                    if (IsLoading)
                    {
                        IsLoading = false;
                        Debug.WriteLine($"[VesselListViewModel] Set IsLoading=false in finally block (error case)");
                    }
                    Debug.WriteLine($"[VesselListViewModel] Final state: IsLoading={IsLoading}, ShowTable={ShowTable}, HasNoData={HasNoData}, Vessels count={_vessels.Count}");
                    _logging.LogInformation("[DEBUG] Final state: IsLoading={Loading}, ShowTable={Show}, HasNoData={HasNo}, Vessels count={Count}", 
                        IsLoading, ShowTable, HasNoData, _vessels.Count);
                });

                Interlocked.Exchange(ref _loadInProgressFlag, 0);
                Debug.WriteLine($"[VesselListViewModel] === END LoadVesselsAsync ===");
                _logging.LogInformation("=== END LoadVesselsAsync ===");
            }
        }

        private async Task RefreshAsync()
        {
            if (!_isInitialized && !_isInitializing)
            {
                _logging.LogDebug("RefreshAsync invoked before initialization; triggering initialization");
                await InitializeAsync();
                return;
            }

            _logging.LogInformation("Refreshing vessel list");
            
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                CurrentPage = 1;
                SearchQuery = string.Empty;
                SelectedStatus = "ALL";
                SelectedVesselType = "ALL";
            });
            
            await LoadVesselsAsync();
        }

        private void ViewDetails(VesselModel? vessel)
        {
            if (vessel == null) return;

            _logging.LogInformation($"Navigating to vessel detail: {vessel.Id} - {vessel.Name}");
            _navigateToVesselDetail?.Invoke(vessel.Id);
        }

        private void AddNewVessel()
        {
            if (!IsAdmin)
            {
                _logging.LogWarning("Add vessel requested by non-admin user");
                return;
            }

            _logging.LogInformation("Navigating to vessel creation view");
            _navigateToCreateVessel?.Invoke();
        }

        private void EditVessel(VesselModel? vessel)
        {
            if (!IsAdmin || vessel == null)
            {
                _logging.LogWarning("Edit vessel request blocked (IsAdmin: {IsAdmin}, HasVessel: {HasVessel})", IsAdmin, vessel != null);
                return;
            }

            _logging.LogInformation("Navigating to edit vessel: {VesselId}", vessel.Id);
            if (_navigateToEditVessel != null)
            {
                _navigateToEditVessel(vessel.Id);
            }
            else
            {
                // Fallback to detail view if dedicated edit view isn't provided yet
                _navigateToVesselDetail?.Invoke(vessel.Id);
            }
        }

        private async Task DeleteVesselAsync(VesselModel? vessel)
        {
            if (!IsAdmin || vessel == null)
            {
                _logging.LogWarning("Delete vessel request blocked (IsAdmin: {IsAdmin}, HasVessel: {HasVessel})", IsAdmin, vessel != null);
                return;
            }

            _logging.LogInformation("Delete vessel requested: {VesselId}", vessel.Id);

            if (_deleteVesselHandler != null)
            {
                await _deleteVesselHandler(vessel);
            }
            else
            {
                _logging.LogWarning("Delete handler not provided; skipping delete action for vessel {VesselId}", vessel.Id);
            }
        }

        private async Task NextPageAsync()
        {
            if (!_isInitialized && !_isInitializing)
            {
                _logging.LogDebug("NextPageAsync skipped because view model not initialized");
                return;
            }

            if (CanGoToNextPage)
            {
                await Dispatcher.UIThread.InvokeAsync(() => CurrentPage++);
                await LoadVesselsAsync();
            }
        }

        private async Task PreviousPageAsync()
        {
            if (!_isInitialized && !_isInitializing)
            {
                _logging.LogDebug("PreviousPageAsync skipped because view model not initialized");
                return;
            }

            if (CanGoToPreviousPage)
            {
                await Dispatcher.UIThread.InvokeAsync(() => CurrentPage--);
                await LoadVesselsAsync();
            }
        }

        private async Task GoToPageAsync(int pageNumber)
        {
            if (!_isInitialized && !_isInitializing)
            {
                _logging.LogDebug("GoToPageAsync skipped because view model not initialized");
                return;
            }

            if (pageNumber >= 1 && pageNumber <= TotalPages && pageNumber != CurrentPage)
            {
                await Dispatcher.UIThread.InvokeAsync(() => CurrentPage = pageNumber);
                await LoadVesselsAsync();
            }
        }

        public async Task SortByAsync(string columnKey)
        {
            if (!_isInitialized && !_isInitializing)
            {
                _logging.LogDebug("SortByAsync skipped because view model not initialized");
                return;
            }

            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                if (SortColumn == columnKey)
                {
                    SortDirection = SortDirection == "asc" ? "desc" : "asc";
                }
                else
                {
                    SortColumn = columnKey;
                    SortDirection = "asc";
                }
            });

            await LoadVesselsAsync();
        }

        public void SetCurrentUserRole(string? role)
        {
            var normalizedRole = role?.Trim().ToLowerInvariant() ?? string.Empty;

            Dispatcher.UIThread.Post(() =>
            {
                CurrentUserRole = normalizedRole;
                IsAdmin = normalizedRole == "admin";
            });
        }

        #endregion

        #region Helper Methods

        private void OnVesselsCollectionChanged(object? sender, NotifyCollectionChangedEventArgs e)
        {
            Debug.WriteLine($"[VesselListViewModel] OnVesselsCollectionChanged: Action={e.Action}, NewItems count={e.NewItems?.Count ?? 0}, OldItems count={e.OldItems?.Count ?? 0}");
            _ = RunOnUiThreadAsync(() =>
            {
                this.RaisePropertyChanged(nameof(HasNoData));
                this.RaisePropertyChanged(nameof(ShowTable));
            });
        }

        private void ReplaceVesselCollection(IEnumerable<VesselModel> vessels)
        {
            Debug.WriteLine($"[VesselListViewModel] ReplaceVesselCollection called - vessels param count: {vessels?.Count() ?? 0}");
            _logging.LogInformation("[DEBUG] ReplaceVesselCollection called - vessels param count: {Count}, IsUIThread: {IsUI}",
                vessels?.Count() ?? 0, Dispatcher.UIThread.CheckAccess());

            if (!Dispatcher.UIThread.CheckAccess())
            {
                Debug.WriteLine($"[VesselListViewModel] Not on UI thread, posting to dispatcher");
                _logging.LogInformation("[DEBUG] Not on UI thread, posting to dispatcher");
                Dispatcher.UIThread.Post(() => ReplaceVesselCollection(vessels));
                return;
            }

            try
            {
                Debug.WriteLine($"[VesselListViewModel] Starting to clear collection");
                _logging.LogInformation("[DEBUG] Clearing vessels collection - current count: {Count}", _vessels.Count);
                _vessels.Clear();
                Debug.WriteLine($"[VesselListViewModel] Cleared - new count: {_vessels.Count}");
                _logging.LogInformation("[DEBUG] Cleared - new count: {Count}", _vessels.Count);

                if (vessels is ICollection<VesselModel> collection && collection.Count == 0)
                {
                    Debug.WriteLine($"[VesselListViewModel] Vessels collection is empty, returning early");
                    _logging.LogInformation("[DEBUG] Vessels collection is empty, returning early");
                    return;
                }

                var vesselList = vessels.ToList();
                Debug.WriteLine($"[VesselListViewModel] Starting to add {vesselList.Count} vessels");
                _logging.LogInformation("[DEBUG] Adding {Count} vessels to collection", vesselList.Count);

                foreach (var vessel in vesselList)
                {
                    Debug.WriteLine($"[VesselListViewModel] Adding vessel: {vessel?.RegistrationNumber}");
                    _vessels.Add(vessel);
                    if (vessel != null)
                    {
                        _logging.LogInformation("[DEBUG] Added vessel: {Registration} - {Name}", 
                            vessel.RegistrationNumber ?? "(null)", 
                            vessel.Name ?? "(null)");
                    }
                }

                _logging.LogInformation("[DEBUG] All vessels added - final count: {Count}", _vessels.Count);
                Debug.WriteLine($"[VesselListViewModel] All vessels added - final count: {_vessels.Count}");
            }
            finally
            {
                // Raise property changes to notify UI of collection updates
                this.RaisePropertyChanged(nameof(Vessels));
                this.RaisePropertyChanged(nameof(HasNoData));
                this.RaisePropertyChanged(nameof(ShowTable));

                Debug.WriteLine($"[VesselListViewModel] ReplaceVesselCollection COMPLETE - final count: {_vessels.Count}, ShowTable={ShowTable}, HasNoData={HasNoData}");
                _logging.LogInformation("[DEBUG] Raised property changed events - HasNoData={HasNo}, ShowTable={Show}", HasNoData, ShowTable);
            }
        }


        private void UpdatePaginationNumbers()
        {
            if (!Dispatcher.UIThread.CheckAccess())
            {
                Dispatcher.UIThread.Post(UpdatePaginationNumbers);
                return;
            }

            _pageNumbers.Clear();

            if (TotalPages <= 0)
            {
                return;
            }

            const int maxButtons = 5;
            var startPage = Math.Max(1, CurrentPage - maxButtons / 2);
            var endPage = Math.Min(TotalPages, startPage + maxButtons - 1);

            if (endPage - startPage + 1 < maxButtons)
            {
                startPage = Math.Max(1, endPage - maxButtons + 1);
            }

            for (var page = startPage; page <= endPage; page++)
            {
                _pageNumbers.Add(page);
            }
        }

        public string GetStatusBadgeColor(string status)
        {
            return status switch
            {
                "ACTIVE" => "#22C55E",        // Green
                "MAINTENANCE" => "#F97316",   // Orange
                "INACTIVE" => "#6B7280",      // Gray
                "DECOMMISSIONED" => "#EF4444", // Red
                _ => "#9CA3AF"                 // Light Gray
            };
        }

        public string GetStatusText(string status)
        {
            return status switch
            {
                "ACTIVE" => "Đang hoạt động",
                "MAINTENANCE" => "Bảo trì",
                "INACTIVE" => "Ngưng hoạt động",
                "DECOMMISSIONED" => "Đã thanh lý",
                _ => "Không xác định"
            };
        }

        #endregion
        private async Task RunOnUiThreadAsync(Action action)
        {
            if (Dispatcher.UIThread.CheckAccess())
            {
                action();
            }
            else
            {
                await Dispatcher.UIThread.InvokeAsync(action);
            }
        }
    }
}
