using Avalonia.Controls;
using Avalonia.Interactivity;

namespace QuanLyTauCa.Desktop.UI.Common.Dialogs;

public partial class InputDialog : Window
{
    private readonly InputDialogViewModel _viewModel = null!;

    // Parameterless constructor for Avalonia XAML loader
    public InputDialog()
    {
        InitializeComponent();
        _viewModel = new InputDialogViewModel();
        DataContext = _viewModel;
    }

    public InputDialog(InputDialogViewModel viewModel)
    {
        InitializeComponent();
        
        _viewModel = viewModel;
        DataContext = _viewModel;
        
        Title = viewModel.Title;
        
        // Auto-focus the TextBox when dialog opens
        Loaded += (s, e) => InputTextBox.Focus();
    }

    private void OnConfirmClicked(object? sender, RoutedEventArgs e)
    {
        // Validate before closing
        if (_viewModel.Validate())
        {
            Close(_viewModel.InputText);
        }
    }

    private void OnCancelClicked(object? sender, RoutedEventArgs e)
    {
        Close(null);
    }
}
