using Avalonia.Controls;
using System;

namespace QuanLyTauCa.Desktop.UI.Features.TripManagement
{
    public partial class TripManagementView : UserControl
    {
        public TripManagementView()
        {
            InitializeComponent();
            
            // Call InitializeAsync when view is loaded - using async void to prevent deadlock
            this.Loaded += OnViewLoaded;
        }

        private async void OnViewLoaded(object? sender, Avalonia.Interactivity.RoutedEventArgs e)
        {
            System.Console.WriteLine("🎬 TripManagementView.Loaded event FIRED");
            QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write("View.Loaded FIRED");
            
            System.Console.WriteLine($"   DataContext type: {DataContext?.GetType().Name ?? "NULL"}");
            
            if (DataContext is TripManagementViewModel viewModel)
            {
                System.Console.WriteLine("   ✅ DataContext is TripManagementViewModel, calling InitializeAsync...");
                QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write("About to call InitializeAsync");
                
                try
                {
                    await viewModel.InitializeAsync();
                    QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write("InitializeAsync COMPLETED");
                    System.Console.WriteLine("   ✅ InitializeAsync completed!");
                }
                catch (Exception ex)
                {
                    QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write($"EXCEPTION in OnViewLoaded: {ex.GetType().Name}");
                    QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write($"Message: {ex.Message}");
                    System.Console.WriteLine($"   ❌ Error in InitializeAsync: {ex.Message}");
                }
            }
            else
            {
                System.Console.WriteLine("   ❌ DataContext is NOT TripManagementViewModel!");
                QuanLyTauCa.Desktop.UI.Helpers.DebugLog.Write("DataContext is NOT ViewModel");
            }
        }
    }
}
