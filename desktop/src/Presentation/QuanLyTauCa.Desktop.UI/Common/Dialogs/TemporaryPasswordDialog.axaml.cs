using Avalonia;
using Avalonia.Controls;
using Avalonia.Interactivity;
using System;
using System.Threading.Tasks;

namespace QuanLyTauCa.Desktop.UI.Common.Dialogs;

public partial class TemporaryPasswordDialog : Window
{
    private readonly string _temporaryPassword = string.Empty;

    // Parameterless constructor for Avalonia XAML loader  
    public TemporaryPasswordDialog()
    {
        InitializeComponent();
        Title = "Mật khẩu tạm thời";
        _temporaryPassword = "";
    }

    public TemporaryPasswordDialog(string username, string temporaryPassword)
    {
        InitializeComponent();

        Title = "Mật khẩu tạm thời";
        TitleText.Text = "Đã tạo mật khẩu tạm thời";
        UsernameText.Text = username;
        PasswordText.Text = temporaryPassword;
        _temporaryPassword = temporaryPassword;
    }

    private async void OnCopyClicked(object? sender, RoutedEventArgs e)
    {
        try
        {
            var clipboard = TopLevel.GetTopLevel(this)?.Clipboard;
            if (clipboard != null)
            {
                await clipboard.SetTextAsync(_temporaryPassword);
                CopyStatusText.Text = "Đã sao chép vào clipboard";
            }
            else
            {
                CopyStatusText.Text = "Không thể truy cập clipboard";
            }
        }
        catch (Exception ex)
        {
            CopyStatusText.Text = $"Lỗi khi sao chép: {ex.Message}";
        }
    }

    private void OnCloseClicked(object? sender, RoutedEventArgs e)
    {
        Close();
    }
}
