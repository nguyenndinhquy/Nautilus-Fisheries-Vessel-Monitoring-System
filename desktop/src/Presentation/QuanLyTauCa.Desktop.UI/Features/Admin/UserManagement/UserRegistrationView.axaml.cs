using System;
using Avalonia.Controls;
using Avalonia.Interactivity;

namespace QuanLyTauCa.Desktop.UI.Features.Admin.UserManagement;

public partial class UserRegistrationView : UserControl
{
    private bool _initialized;

    public UserRegistrationView()
    {
        InitializeComponent();
        Loaded += OnLoaded;
        DataContextChanged += OnDataContextChanged;
    }

    private void OnLoaded(object? sender, RoutedEventArgs e)
    {
        InitializeViewModelOnce();
    }

    private void OnDataContextChanged(object? sender, EventArgs e)
    {
        if (!_initialized)
        {
            InitializeViewModelOnce();
        }
    }

    private async void InitializeViewModelOnce()
    {
        if (_initialized)
        {
            return;
        }

        if (DataContext is UserRegistrationViewModel vm)
        {
            _initialized = true;
            await vm.InitializeAsync();
        }
    }

    private void PageSize_OnSelectionChanged(object? sender, SelectionChangedEventArgs e)
    {
        if (DataContext is not UserRegistrationViewModel vm)
        {
            return;
        }

        if (sender is ComboBox comboBox && comboBox.SelectedItem is int pageSize)
        {
            vm.ChangePageSizeCommand.Execute(pageSize);
        }
    }
}
