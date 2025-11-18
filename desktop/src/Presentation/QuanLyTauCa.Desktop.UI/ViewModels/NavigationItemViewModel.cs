using System.Windows.Input;
using CommunityToolkit.Mvvm.ComponentModel;

namespace QuanLyTauCa.Desktop.UI.ViewModels;

public partial class NavigationItemViewModel : ObservableObject
{
    [ObservableProperty]
    private string _label;

    [ObservableProperty]
    private string _iconData;

    public ICommand Command { get; }

    public NavigationItemViewModel(string label, string iconData, ICommand command)
    {
        _label = label;
        _iconData = iconData;
        Command = command;
    }
}
