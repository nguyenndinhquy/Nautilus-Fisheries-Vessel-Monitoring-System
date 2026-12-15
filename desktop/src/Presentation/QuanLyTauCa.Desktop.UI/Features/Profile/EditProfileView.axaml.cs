using Avalonia.Controls;
using QuanLyTauCa.Desktop.UI.Features.Profile;

namespace QuanLyTauCa.Desktop.UI.Features.Profile;

public partial class EditProfileView : Window
{
    public EditProfileView()
    {
        InitializeComponent();
    }

    public EditProfileView(EditProfileViewModel viewModel) : this()
    {
        DataContext = viewModel;
        
        // Subscribe to close event
        viewModel.CloseRequested += (s, e) => Close();
    }
}
