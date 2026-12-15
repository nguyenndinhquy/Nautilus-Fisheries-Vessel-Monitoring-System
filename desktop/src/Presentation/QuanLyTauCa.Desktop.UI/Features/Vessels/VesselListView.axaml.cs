using System;
using System.Collections;
using System.Diagnostics;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;
using Avalonia;
using Avalonia.Controls;
using Avalonia.Interactivity;
using Avalonia.Markup.Xaml;
using QuanLyTauCa.Desktop.UI.Models;

namespace QuanLyTauCa.Desktop.UI.Features.Vessels;

public partial class VesselListView : UserControl
{
    private readonly DataGrid? _dataGrid;
    private VesselListViewModel? _initializedViewModel;

    public VesselListView()
    {
        InitializeComponent();

        _dataGrid = this.FindControl<DataGrid>("VesselDataGrid");
        if (_dataGrid != null)
        {
            _dataGrid.DoubleTapped += OnDataGridDoubleTapped;
            _dataGrid.Loaded += OnDataGridLoaded;
            _dataGrid.PropertyChanged += OnDataGridPropertyChanged;
        }

        Loaded += OnLoaded;
        DataContextChanged += OnDataContextChanged;
    }

    private void OnLoaded(object? sender, RoutedEventArgs e)
    {
        _ = InitializeViewModelAsync("Loaded");
    }

    private void OnDataGridDoubleTapped(object? sender, RoutedEventArgs e)
    {
        if (_dataGrid?.SelectedItem is not VesselModel vessel)
        {
            return;
        }

        if (DataContext is VesselListViewModel viewModel)
        {
            var command = (ICommand)viewModel.ViewDetailsCommand;
            if (command.CanExecute(vessel))
            {
                command.Execute(vessel);
            }
        }
    }

    private void OnDataGridLoaded(object? sender, RoutedEventArgs e)
    {
        LogDataGridState("Loaded");
    }

    private void OnDataGridPropertyChanged(object? sender, AvaloniaPropertyChangedEventArgs change)
    {
        if (change.Property == ItemsControl.ItemsSourceProperty)
        {
            LogDataGridState(change.Property?.Name ?? "PropertyChanged");
        }
    }

    private void OnDataContextChanged(object? sender, EventArgs e)
    {
        LogDataGridState("DataContextChanged");
        _ = InitializeViewModelAsync("DataContextChanged");
    }

    protected override void OnDetachedFromVisualTree(VisualTreeAttachmentEventArgs e)
    {
        base.OnDetachedFromVisualTree(e);

        if (_dataGrid != null)
        {
            _dataGrid.DoubleTapped -= OnDataGridDoubleTapped;
            _dataGrid.Loaded -= OnDataGridLoaded;
            _dataGrid.PropertyChanged -= OnDataGridPropertyChanged;
        }

        Loaded -= OnLoaded;
        DataContextChanged -= OnDataContextChanged;
        _initializedViewModel = null;
    }

    private async Task InitializeViewModelAsync(string reason)
    {
        Debug.WriteLine($"[VesselListView] InitializeViewModelAsync called: reason={reason}, DataContext={DataContext?.GetType().Name ?? "null"}");

        if (DataContext is not VesselListViewModel viewModel)
        {
            Debug.WriteLine($"[VesselListView] DataContext is not VesselListViewModel, returning");
            return;
        }

        Debug.WriteLine($"[VesselListView] DataContext is VesselListViewModel");

        if (ReferenceEquals(_initializedViewModel, viewModel))
        {
            Debug.WriteLine($"[VesselListView] ViewModel already initialized, returning");
            return;
        }

        _initializedViewModel = viewModel;
        Debug.WriteLine($"[VesselListView] Calling InitializeAsync on ViewModel");
        try
        {
            await viewModel.InitializeAsync();
            Debug.WriteLine($"[VesselListView] InitializeAsync completed successfully");
        }
        catch (Exception ex)
        {
            Debug.WriteLine($"[VesselListView] InitializeAsync threw exception: {ex.Message}");
            Debug.WriteLine($"[VesselListView] Stack trace: {ex.StackTrace}");
        }
    }

    private void LogDataGridState(string reason)
    {
        if (_dataGrid is null)
        {
            return;
        }

        var itemsSourceDescription = "null";
        var itemCount = 0;
        if (_dataGrid.ItemsSource is IEnumerable enumerable)
        {
            var list = enumerable.Cast<object>().ToList();
            itemCount = list.Count;
            itemsSourceDescription = $"{enumerable.GetType().Name}";
        }

        var columnCount = _dataGrid.Columns?.Count ?? 0;
        Debug.WriteLine($"[VesselDataGrid] {reason} -> ItemsSource: {itemsSourceDescription}, Items: {itemCount}, Columns: {columnCount}");
    }

    private void InitializeComponent()
    {
        AvaloniaXamlLoader.Load(this);
    }

    private void Button_ActualThemeVariantChanged(object? sender, EventArgs e)
    {
    }
}
