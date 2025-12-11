using Avalonia.Controls;

namespace QuanLyTauCa.Desktop.UI.Features.MonitoringAndMap
{
    public partial class MonitoringAndMapView : UserControl
    {
        public MonitoringAndMapView()
        {
            InitializeComponent();
            
            // Initialize ViewModel
            var viewModel = new MonitoringAndMapViewModel();
            DataContext = viewModel;
            
            // Wire up map click event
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
