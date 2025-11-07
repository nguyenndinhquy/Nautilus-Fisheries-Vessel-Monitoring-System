using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Reactive;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Input;
using Avalonia.Threading;
using MediatR;
using ReactiveUI;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Features.Vessels;
using QuanLyTauCa.Application.Features.Statistics;
using QuanLyTauCa.Desktop.UI.Common.ViewModels;

namespace QuanLyTauCa.Desktop.UI.Features.VesselManagement;

/// <summary>
/// ViewModel cho danh sách tàu cá với đầy đủ chức năng thống kê và quản lý
/// </summary>
public class VesselListViewModel : ViewModelBase
{
    private readonly IMediator _mediator;
    private readonly ILoggingService _logger;
    private CancellationTokenSource? _loadCancellationTokenSource;

    // Statistics Properties
    private int _totalVessels;
    private int _activeVessels;
    private int _maintenanceVessels;
    private int _inactiveVessels;

    // Pagination Properties
    private int _currentPage = 1;
    private int _pageSize = 10;
    private int _totalPages;
    private bool _hasNextPage;
    private bool _hasPreviousPage;

    public int TotalVessels
    {
        get => _totalVessels;
        set => this.RaiseAndSetIfChanged(ref _totalVessels, value);
    }

    public int ActiveVessels
    {
        get => _activeVessels;
        set => this.RaiseAndSetIfChanged(ref _activeVessels, value);
    }

    public int MaintenanceVessels
    {
        get => _maintenanceVessels;
        set => this.RaiseAndSetIfChanged(ref _maintenanceVessels, value);
    }

    public int InactiveVessels
    {
        get => _inactiveVessels;
        set => this.RaiseAndSetIfChanged(ref _inactiveVessels, value);
    }

    public int CurrentPage
    {
        get => _currentPage;
        set => this.RaiseAndSetIfChanged(ref _currentPage, value);
    }

    public int PageSize
    {
        get => _pageSize;
        set => this.RaiseAndSetIfChanged(ref _pageSize, value);
    }

    public int TotalPages
    {
        get => _totalPages;
        set => this.RaiseAndSetIfChanged(ref _totalPages, value);
    }

    public bool HasNextPage
    {
        get => _hasNextPage;
        set => this.RaiseAndSetIfChanged(ref _hasNextPage, value);
    }

    public bool HasPreviousPage
    {
        get => _hasPreviousPage;
        set => this.RaiseAndSetIfChanged(ref _hasPreviousPage, value);
    }

    // Vessel Collection
    public ObservableCollection<VesselDto> Vessels { get; } = new();

    // Commands
    public ICommand LoadDataCommand { get; }
    public ICommand RefreshCommand { get; }
    public ICommand AddNewVesselCommand { get; }
    public ReactiveCommand<System.Reactive.Unit, System.Reactive.Unit> NextPageCommand { get; }
    public ReactiveCommand<System.Reactive.Unit, System.Reactive.Unit> PreviousPageCommand { get; }
    public ReactiveCommand<string, System.Reactive.Unit> DeleteVesselCommand { get; }

    // Events
    public event EventHandler<string>? NavigationRequested;

    public VesselListViewModel(IMediator mediator, ILoggingService logger)
    {
        _mediator = mediator;
        _logger = logger;

        // Initialize commands with MainThreadScheduler to prevent thread affinity issues
        LoadDataCommand = new AsyncCommand(LoadAllDataAsync);
        RefreshCommand = new AsyncCommand(LoadAllDataAsync);
        AddNewVesselCommand = new AsyncCommand(OpenAddVesselDialogAsync);
        DeleteVesselCommand = ReactiveCommand.CreateFromTask<string>(DeleteVesselAsync);
        NextPageCommand = ReactiveCommand.Create(NextPage, this.WhenAnyValue(x => x.HasNextPage));
        PreviousPageCommand = ReactiveCommand.Create(PreviousPage, this.WhenAnyValue(x => x.HasPreviousPage));

        // Auto-load data when ViewModel is initialized
        _ = LoadAllDataAsync();
    }

    /// <summary>
    /// Tải tất cả dữ liệu: thống kê và danh sách tàu
    /// </summary>
    private async Task LoadAllDataAsync()
    {
        // Cancel any ongoing load operation
        _loadCancellationTokenSource?.Cancel();
        _loadCancellationTokenSource?.Dispose();
        _loadCancellationTokenSource = new CancellationTokenSource();

        var cancellationToken = _loadCancellationTokenSource.Token;

        if (IsLoading) return;

        try
        {
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                IsLoading = true;
                ClearError();
            });

            _logger.LogInformation("Loading vessel data and statistics (Page: {Page})", CurrentPage);

            // Tải song song statistics và vessels
            var statisticsTask = LoadStatisticsAsync(cancellationToken);
            var vesselsTask = LoadVesselsAsync(cancellationToken);

            await Task.WhenAll(statisticsTask, vesselsTask);

            if (!cancellationToken.IsCancellationRequested)
            {
                _logger.LogInformation("Successfully loaded all vessel data");
            }
        }
        catch (OperationCanceledException)
        {
            _logger.LogInformation("Load operation was cancelled");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to load vessel data");
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = ex is UnauthorizedAccessException
                    ? "Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại."
                    : $"Không thể tải dữ liệu: {ex.Message}";
            });
        }
        finally
        {
            await Dispatcher.UIThread.InvokeAsync(() => IsLoading = false);
        }
    }

    /// <summary>
    /// Tải thống kê tàu cá
    /// </summary>
    private async Task LoadStatisticsAsync(CancellationToken cancellationToken)
    {
        try
        {
            _logger.LogInformation("Loading vessel statistics");

            var query = new GetVesselStatisticsQuery();
            var statistics = await _mediator.Send(query, cancellationToken);

            if (cancellationToken.IsCancellationRequested)
                return;

            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                TotalVessels = statistics.TotalVessels;
                ActiveVessels = statistics.ActiveVessels;
                InactiveVessels = statistics.InactiveVessels;
                MaintenanceVessels = statistics.MaintenanceVessels;
            });

            _logger.LogInformation(
                "Loaded statistics - Total: {Total}, Active: {Active}, Inactive: {Inactive}, Maintenance: {Maintenance}",
                statistics.TotalVessels,
                statistics.ActiveVessels,
                statistics.InactiveVessels,
                statistics.MaintenanceVessels
            );
        }
        catch (OperationCanceledException)
        {
            _logger.LogInformation("Statistics loading was cancelled");
            throw;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to load vessel statistics");
            // Không throw để không làm gián đoạn việc tải vessels
        }
    }

    /// <summary>
    /// Tải danh sách tàu cá với pagination
    /// </summary>
    private async Task LoadVesselsAsync(CancellationToken cancellationToken)
    {
        try
        {
            _logger.LogInformation("Loading vessel list (Page: {Page}, Size: {Size})", CurrentPage, PageSize);

            var query = new GetVesselListQuery
            {
                Page = CurrentPage,
                PageSize = PageSize
            };

            var result = await _mediator.Send(query, cancellationToken);

            if (cancellationToken.IsCancellationRequested)
                return;

            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                Vessels.Clear();
                foreach (var vessel in result.Data)
                {
                    Vessels.Add(vessel);
                }

                // Update pagination info if available
                if (result.Pagination != null)
                {
                    TotalPages = result.Pagination.TotalPages;
                    HasNextPage = result.Pagination.HasNext;
                    HasPreviousPage = result.Pagination.HasPrevious;
                }
            });

            _logger.LogInformation("Loaded {Count} vessels successfully", result.Data.Count);
        }
        catch (OperationCanceledException)
        {
            _logger.LogInformation("Vessel loading was cancelled");
            throw;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to load vessels");
            throw;
        }
    }

    /// <summary>
    /// Chuyển đến trang tiếp theo
    /// </summary>
    private void NextPage()
    {
        if (!Dispatcher.UIThread.CheckAccess())
        {
            Dispatcher.UIThread.Post(NextPage);
            return;
        }
        
        if (HasNextPage)
        {
            CurrentPage++;
            _ = LoadVesselsAsync(_loadCancellationTokenSource?.Token ?? CancellationToken.None);
        }
    }

    /// <summary>
    /// Quay về trang trước
    /// </summary>
    private void PreviousPage()
    {
        if (!Dispatcher.UIThread.CheckAccess())
        {
            Dispatcher.UIThread.Post(PreviousPage);
            return;
        }
        
        if (HasPreviousPage && CurrentPage > 1)
        {
            CurrentPage--;
            _ = LoadVesselsAsync(_loadCancellationTokenSource?.Token ?? CancellationToken.None);
        }
    }

    /// <summary>
    /// Mở dialog để thêm tàu mới
    /// </summary>
    private async Task OpenAddVesselDialogAsync()
    {
        try
        {
            _logger.LogInformation("Opening add vessel dialog");

            // TODO: Implement dialog logic
            // Option 1: Sử dụng Avalonia Dialog
            // var dialog = new AddVesselDialog();
            // var result = await dialog.ShowDialog<bool>(parentWindow);
            
            // Option 2: Navigate to Add Vessel view
            NavigationRequested?.Invoke(this, "AddVessel");

            // Placeholder message
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = "Chức năng thêm tàu mới đang được phát triển...";
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to open add vessel dialog");
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = $"Không thể mở form thêm tàu: {ex.Message}";
            });
        }
    }

    /// <summary>
    /// Request navigation to another view
    /// </summary>
    public void NavigateTo(string destination)
    {
        _logger.LogInformation("Navigation requested to: {Destination}", destination);
        NavigationRequested?.Invoke(this, destination);
    }

    /// <summary>
    /// Xóa tàu cá
    /// </summary>
    private async Task DeleteVesselAsync(string vesselId)
    {
        try
        {
            _logger.LogInformation("Deleting vessel {VesselId}", vesselId);

            // TODO: Show confirmation dialog
            // For now, proceed directly with deletion

            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                IsLoading = true;
                ClearError();
            });

            var command = new DeleteVesselCommand { VesselId = vesselId };
            var success = await _mediator.Send(command);

            if (success)
            {
                _logger.LogInformation("Vessel {VesselId} deleted successfully", vesselId);
                
                // Refresh the list
                await LoadAllDataAsync();
            }
            else
            {
                await Dispatcher.UIThread.InvokeAsync(() =>
                {
                    ErrorMessage = "Không thể xóa tàu. Vui lòng thử lại.";
                });
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to delete vessel {VesselId}", vesselId);
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                ErrorMessage = $"Lỗi khi xóa tàu: {ex.Message}";
            });
        }
        finally
        {
            await Dispatcher.UIThread.InvokeAsync(() => IsLoading = false);
        }
    }

    /// <summary>
    /// Clean up resources
    /// </summary>
    ~VesselListViewModel()
    {
        _loadCancellationTokenSource?.Cancel();
        _loadCancellationTokenSource?.Dispose();
    }
}

// Simple async command implementation
public class AsyncCommand : ICommand
{
    private readonly Func<Task> _execute;
    private bool _isExecuting;

    public AsyncCommand(Func<Task> execute)
    {
        _execute = execute;
    }

    public event EventHandler? CanExecuteChanged;

    public bool CanExecute(object? parameter) => !_isExecuting;

    public async void Execute(object? parameter)
    {
        if (_isExecuting) return;

        _isExecuting = true;
        RaiseCanExecuteChanged();

        try
        {
            await _execute();
        }
        finally
        {
            _isExecuting = false;
            RaiseCanExecuteChanged();
        }
    }

    private void RaiseCanExecuteChanged()
    {
        Dispatcher.UIThread.Post(() => CanExecuteChanged?.Invoke(this, EventArgs.Empty));
    }
}
