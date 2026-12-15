using System;
using System.Threading.Tasks;
using Avalonia;
using Avalonia.Controls;
using Avalonia.Controls.ApplicationLifetimes;
using Avalonia.Threading;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Desktop.UI.Common.Dialogs;

namespace QuanLyTauCa.Desktop.UI.Common.Services;

public class DialogService : IDialogService
{
    private readonly ILoggingService _logger;

    public DialogService(ILoggingService logger)
    {
        _logger = logger;
    }

    public async Task<bool> ShowConfirmationAsync(
        string title,
        string message,
        string confirmButtonText = "Xác nhận",
        string cancelButtonText = "Hủy")
    {
        var owner = GetMainWindow();
        if (owner == null)
        {
            _logger.LogWarning("Confirmation dialog requested but MainWindow is not available.");
            return false;
        }

        var dialog = new ConfirmationDialog(title, message, confirmButtonText, cancelButtonText);

        try
        {
            var operation = Dispatcher.UIThread.InvokeAsync<Task<bool>>(() => dialog.ShowDialog<bool>(owner));
            var showDialogTask = await operation;
            return await showDialogTask;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to show confirmation dialog");
            return false;
        }
    }

    public async Task ShowTemporaryPasswordAsync(string username, string temporaryPassword)
    {
        var owner = GetMainWindow();
        if (owner == null)
        {
            _logger.LogWarning("Temporary password dialog requested but MainWindow is not available");
            return;
        }

        var dialog = new TemporaryPasswordDialog(username, temporaryPassword);
        try
        {
            var operation = Dispatcher.UIThread.InvokeAsync<Task>(() => dialog.ShowDialog(owner));
            var showDialogTask = await operation;
            await showDialogTask;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to show temporary password dialog");
        }
    }

    public async Task ShowInformationAsync(string title, string message)
    {
        var owner = GetMainWindow();
        if (owner == null)
        {
            _logger.LogWarning("Information dialog requested but MainWindow is not available");
            return;
        }

        var dialog = new ConfirmationDialog(title, message, "Đóng", string.Empty, showCancelButton: false);
        try
        {
            var operation = Dispatcher.UIThread.InvokeAsync<Task<bool>>(() => dialog.ShowDialog<bool>(owner));
            var showDialogTask = await operation;
            await showDialogTask;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to show information dialog");
        }
    }

    public async Task<string?> ShowInputDialogAsync(
        string title,
        string message,
        string placeholder = "",
        bool isRequired = false,
        int maxLength = 500)
    {
        var owner = GetMainWindow();
        if (owner == null)
        {
            _logger.LogWarning("Input dialog requested but MainWindow is not available");
            return null;
        }

        var viewModel = new InputDialogViewModel
        {
            Title = title,
            Message = message,
            Placeholder = placeholder,
            IsRequired = isRequired,
            MaxLength = maxLength
        };

        var dialog = new InputDialog(viewModel);
        
        try
        {
            var operation = Dispatcher.UIThread.InvokeAsync<Task<string?>>(() => dialog.ShowDialog<string?>(owner));
            var showDialogTask = await operation;
            return await showDialogTask;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to show input dialog");
            return null;
        }
    }

    private Window? GetMainWindow()
    {
        if (Avalonia.Application.Current?.ApplicationLifetime is IClassicDesktopStyleApplicationLifetime desktop)
        {
            return desktop.MainWindow;
        }

        return null;
    }
}
