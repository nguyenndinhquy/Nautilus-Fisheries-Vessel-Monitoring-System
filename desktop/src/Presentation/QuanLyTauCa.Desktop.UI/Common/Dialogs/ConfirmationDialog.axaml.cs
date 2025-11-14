using Avalonia.Controls;
using Avalonia.Interactivity;

namespace QuanLyTauCa.Desktop.UI.Common.Dialogs;

public partial class ConfirmationDialog : Window
{
    public ConfirmationDialog(
        string title,
    string message,
    string confirmButtonText,
    string cancelButtonText,
    string? subtitle = null,
    bool showCancelButton = true)
    {
        InitializeComponent();

        Title = title;
        TitleText.Text = title;
        SubtitleText.Text = string.IsNullOrWhiteSpace(subtitle)
            ? "Vui lòng xác nhận thao tác"
            : subtitle;
        SubtitleText.IsVisible = !string.IsNullOrWhiteSpace(SubtitleText.Text);
        MessageText.Text = message;
        ConfirmButton.Content = confirmButtonText;
        CancelButton.Content = cancelButtonText;
        CancelButton.IsVisible = showCancelButton;
    }

    private void OnConfirmClicked(object? sender, RoutedEventArgs e)
    {
        Close(true);
    }

    private void OnCancelClicked(object? sender, RoutedEventArgs e)
    {
        Close(false);
    }
}
