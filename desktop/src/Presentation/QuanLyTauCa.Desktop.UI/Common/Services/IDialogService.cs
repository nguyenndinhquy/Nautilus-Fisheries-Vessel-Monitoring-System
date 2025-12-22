using System.Threading.Tasks;

namespace QuanLyTauCa.Desktop.UI.Common.Services;

public interface IDialogService
{
    Task<bool> ShowConfirmationAsync(
        string title,
        string message,
        string confirmButtonText = "Xác nhận",
        string cancelButtonText = "Hủy");

    Task ShowTemporaryPasswordAsync(string username, string temporaryPassword);

    Task ShowInformationAsync(string title, string message);

    /// <summary>
    /// Show input dialog for text input (approval notes, rejection reason, etc.)
    /// </summary>
    /// <param name="title">Dialog title</param>
    /// <param name="message">Dialog message/description</param>
    /// <param name="placeholder">Placeholder text for input</param>
    /// <param name="isRequired">Whether input is required</param>
    /// <param name="maxLength">Maximum input length (default 500)</param>
    /// <returns>User input text if confirmed, null if cancelled</returns>
    Task<string?> ShowInputDialogAsync(
        string title,
        string message,
        string placeholder = "",
        bool isRequired = false,
        int maxLength = 500);
}
