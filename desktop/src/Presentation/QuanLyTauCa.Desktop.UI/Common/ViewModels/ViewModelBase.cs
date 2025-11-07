using ReactiveUI;

namespace QuanLyTauCa.Desktop.UI.Common.ViewModels;

/// <summary>
/// Base class cho tất cả ViewModels trong ứng dụng
/// Kế thừa ReactiveObject để sử dụng ReactiveUI patterns
/// </summary>
public abstract class ViewModelBase : ReactiveObject
{
    private bool _isLoading;
    private string? _errorMessage;

    /// <summary>
    /// Trạng thái loading của ViewModel
    /// Bind vào UI để hiển thị progress indicator
    /// </summary>
    public bool IsLoading
    {
        get => _isLoading;
        set => this.RaiseAndSetIfChanged(ref _isLoading, value);
    }

    /// <summary>
    /// Thông báo lỗi (nếu có)
    /// Bind vào UI để hiển thị error message
    /// </summary>
    public string? ErrorMessage
    {
        get => _errorMessage;
        set => this.RaiseAndSetIfChanged(ref _errorMessage, value);
    }

    /// <summary>
    /// Xóa thông báo lỗi
    /// </summary>
    protected void ClearError()
    {
        ErrorMessage = null;
    }
}
