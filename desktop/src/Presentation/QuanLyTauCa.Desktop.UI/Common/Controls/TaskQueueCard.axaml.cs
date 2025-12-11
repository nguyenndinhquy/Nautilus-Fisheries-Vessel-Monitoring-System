using Avalonia;
using Avalonia.Controls;
using Avalonia.Media;

namespace QuanLyTauCa.Desktop.UI.Common.Controls
{
    public partial class TaskQueueCard : UserControl
    {
        public static readonly StyledProperty<string> TitleProperty =
            AvaloniaProperty.Register<TaskQueueCard, string>(nameof(Title), "Tasks");

        public static readonly StyledProperty<string> DescriptionProperty =
            AvaloniaProperty.Register<TaskQueueCard, string>(nameof(Description), "Pending tasks");

        public static readonly StyledProperty<string> CountProperty =
            AvaloniaProperty.Register<TaskQueueCard, string>(nameof(Count), "0");

        public static readonly StyledProperty<IBrush?> CountBackgroundProperty =
            AvaloniaProperty.Register<TaskQueueCard, IBrush?>(nameof(CountBackground), Brushes.Orange);

        public static readonly StyledProperty<object?> CardContentProperty =
            AvaloniaProperty.Register<TaskQueueCard, object?>(nameof(CardContent));

        public string Title
        {
            get => GetValue(TitleProperty);
            set => SetValue(TitleProperty, value);
        }

        public string Description
        {
            get => GetValue(DescriptionProperty);
            set => SetValue(DescriptionProperty, value);
        }

        public string Count
        {
            get => GetValue(CountProperty);
            set => SetValue(CountProperty, value);
        }

        public IBrush? CountBackground
        {
            get => GetValue(CountBackgroundProperty);
            set => SetValue(CountBackgroundProperty, value);
        }

        public object? CardContent
        {
            get => GetValue(CardContentProperty);
            set => SetValue(CardContentProperty, value);
        }

        public TaskQueueCard()
        {
            InitializeComponent();
        }
    }
}
