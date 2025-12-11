using Avalonia;
using Avalonia.Controls;
using Avalonia.Media;

namespace QuanLyTauCa.Desktop.UI.Common.Controls
{
    public partial class KpiCard : UserControl
    {
        public static readonly StyledProperty<string> TitleProperty =
            AvaloniaProperty.Register<KpiCard, string>(nameof(Title), "KPI");

        public static readonly StyledProperty<string> ValueProperty =
            AvaloniaProperty.Register<KpiCard, string>(nameof(Value), "0");

        public static readonly StyledProperty<string> TrendTextProperty =
            AvaloniaProperty.Register<KpiCard, string>(nameof(TrendText), "");

        public static readonly StyledProperty<string> SubTextProperty =
            AvaloniaProperty.Register<KpiCard, string>(nameof(SubText), "");

        public static readonly StyledProperty<string?> IconDataProperty =
            AvaloniaProperty.Register<KpiCard, string?>(nameof(IconData));

        public static readonly StyledProperty<IBrush?> IconColorProperty =
            AvaloniaProperty.Register<KpiCard, IBrush?>(nameof(IconColor), Brushes.White);

        public static readonly StyledProperty<IBrush?> IconBackgroundProperty =
            AvaloniaProperty.Register<KpiCard, IBrush?>(nameof(IconBackground), Brushes.Blue);

        public static readonly StyledProperty<IBrush?> TrendColorProperty =
            AvaloniaProperty.Register<KpiCard, IBrush?>(nameof(TrendColor), Brushes.Gray);

        public string Title
        {
            get => GetValue(TitleProperty);
            set => SetValue(TitleProperty, value);
        }

        public string Value
        {
            get => GetValue(ValueProperty);
            set => SetValue(ValueProperty, value);
        }

        public string TrendText
        {
            get => GetValue(TrendTextProperty);
            set => SetValue(TrendTextProperty, value);
        }

        public string SubText
        {
            get => GetValue(SubTextProperty);
            set => SetValue(SubTextProperty, value);
        }

        public string? IconData
        {
            get => GetValue(IconDataProperty);
            set => SetValue(IconDataProperty, value);
        }

        public IBrush? IconColor
        {
            get => GetValue(IconColorProperty);
            set => SetValue(IconColorProperty, value);
        }

        public IBrush? IconBackground
        {
            get => GetValue(IconBackgroundProperty);
            set => SetValue(IconBackgroundProperty, value);
        }

        public IBrush? TrendColor
        {
            get => GetValue(TrendColorProperty);
            set => SetValue(TrendColorProperty, value);
        }

        public KpiCard()
        {
            InitializeComponent();
        }
    }
}
