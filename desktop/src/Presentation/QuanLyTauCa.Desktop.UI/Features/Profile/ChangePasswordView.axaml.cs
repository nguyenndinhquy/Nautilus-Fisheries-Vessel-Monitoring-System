using Avalonia.Controls;
using Avalonia.Markup.Xaml;

namespace QuanLyTauCa.Desktop.UI.Features.Profile;

public partial class ChangePasswordView : Window
{
    public ChangePasswordView()
    {
        InitializeComponent();
    }

    public ChangePasswordView(ChangePasswordViewModel viewModel) : this()
    {
        DataContext = viewModel;
        
        // Subscribe to close event
        viewModel.CloseRequested += (s, e) => Close();
    }

    private void InitializeComponent()
    {
        AvaloniaXamlLoader.Load(this);
    }
}
