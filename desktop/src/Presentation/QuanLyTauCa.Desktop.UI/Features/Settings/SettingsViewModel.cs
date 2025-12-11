using System.Collections.ObjectModel;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;

namespace QuanLyTauCa.Desktop.UI.Features.Settings
{
    public partial class SettingsViewModel : ObservableObject
    {
        [ObservableProperty]
        private bool _isDarkMode;

        [ObservableProperty]
        private string _selectedLanguage = "Tiếng Việt";

        [ObservableProperty]
        private string _appVersion = "1.0.0";

        public ObservableCollection<string> Languages { get; } = new()
        {
            "Tiếng Việt",
            "English"
        };

        public SettingsViewModel()
        {
            // Load saved settings (Mock)
            IsDarkMode = false;
        }

        [RelayCommand]
        private void SaveSettings()
        {
            // TODO: Save to SecureStorage or UserPreferences
        }

        [RelayCommand]
        private void CheckForUpdates()
        {
            // TODO: Check for updates logic
        }
    }
}
