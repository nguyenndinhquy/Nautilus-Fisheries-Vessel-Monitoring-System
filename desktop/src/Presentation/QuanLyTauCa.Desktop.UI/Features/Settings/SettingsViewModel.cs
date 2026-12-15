using System;
using System.Collections.ObjectModel;
using System.Threading.Tasks;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Interfaces.Services;
using QuanLyTauCa.Application.Common.Models;
using QuanLyTauCa.Desktop.UI.Common.Services;

namespace QuanLyTauCa.Desktop.UI.Features.Settings
{
    public partial class SettingsViewModel : ObservableObject
    {
        private readonly IAuthService _authService;
        private readonly ISecureStorageService _secureStorageService;
        private readonly INavigationService _navigationService;
        private readonly ILoggingService _logger;

        [ObservableProperty]
        private bool _isDarkMode;

        [ObservableProperty]
        private string _selectedLanguage = "Tiếng Việt";

        [ObservableProperty]
        private string _appVersion = "1.0.0";

        [ObservableProperty]
        private UserProfileData? _userProfile;

        [ObservableProperty]
        private bool _isLoading;

        public ObservableCollection<string> Languages { get; } = new()
        {
            "Tiếng Việt",
            "English"
        };

        // Design-time constructor
        public SettingsViewModel()
        {
             _authService = null!;
             _secureStorageService = null!;
             _navigationService = null!;
             _logger = null!;
        }

        public SettingsViewModel(
            IAuthService authService,
            ISecureStorageService secureStorageService,
            INavigationService navigationService,
            ILoggingService logger)
        {
            _authService = authService;
            _secureStorageService = secureStorageService;
            _navigationService = navigationService;
            _logger = logger;

            // Load saved settings
            IsDarkMode = false;
            
            // Trigger loading user profile
            _ = LoadUserProfileAsync();
        }

        private async Task LoadUserProfileAsync()
        {
            try
            {
                IsLoading = true;
                var response = await _authService.GetCurrentUserProfileAsync(System.Threading.CancellationToken.None);
                
                if (response != null && response.Success && response.Data != null)
                {
                    UserProfile = response.Data;
                }
                else
                {
                    // Fallback or handle error
                    _logger.LogWarning("Failed to load user profile: {Message}", response?.Message);
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error loading user profile in SettingsViewModel");
            }
            finally
            {
                IsLoading = false;
            }
        }

        [RelayCommand]
        private async Task SaveSettings()
        {
            try
            {
                // Example: Save language preference
                await _secureStorageService.SaveAsync("AppLanguage", SelectedLanguage);
                // In a real app, you would apply the language change here
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error saving settings");
            }
        }

        [RelayCommand]
        private void CheckForUpdates()
        {
            // TODO: Integrate with auto-update logic
        }

        [RelayCommand]
        private async Task Logout()
        {
            try
            {
                // 1. Clear local secure storage (tokens)
                await _secureStorageService.ClearAllAsync();

                // 2. Navigate back to Login
                _navigationService.NavigateToLogin(); 
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error during logout");
            }
        }
    }
}
