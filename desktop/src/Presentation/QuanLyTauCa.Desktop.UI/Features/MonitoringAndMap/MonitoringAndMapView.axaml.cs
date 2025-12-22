using Avalonia.Controls;

namespace QuanLyTauCa.Desktop.UI.Features.MonitoringAndMap
{
    public partial class MonitoringAndMapView : UserControl
    {
        // Parameterless constructor for XAML
        public MonitoringAndMapView() : this(null!)
        {
        }

        public MonitoringAndMapView(MonitoringAndMapViewModel? viewModel)
        {
            InitializeComponent();
            
            // Set ViewModel from DI
            if (viewModel != null)
            {
                DataContext = viewModel;
            }
            
            // Wire up map click event
            if (MapControl != null)
            {
                MapControl.Info += (sender, args) =>
                {
                    if (DataContext is MonitoringAndMapViewModel vm)
                    {
                        var mapInfo = args.GetMapInfo(MapControl.Map.Layers);
                        vm.OnMapClicked(mapInfo);
                    }
                };
            }
        }
    }
}
