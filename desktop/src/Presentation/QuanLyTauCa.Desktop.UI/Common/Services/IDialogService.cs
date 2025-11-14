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
}
