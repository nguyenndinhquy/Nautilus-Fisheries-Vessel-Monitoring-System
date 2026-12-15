namespace QuanLyTauCa.Application.Common.Interfaces;

/// <summary>
/// Interface cho Logging Service
/// Sử dụng để ghi log trong toàn bộ ứng dụng
/// Triển khai trong Infrastructure layer với Serilog
/// </summary>
public interface ILoggingService
{
    /// <summary>
    /// Ghi log thông tin (Information level)
    /// </summary>
    /// <param name="message">Nội dung log</param>
    /// <param name="args">Tham số bổ sung</param>
    void LogInformation(string message, params object[] args);

    /// <summary>
    /// Ghi log cảnh báo (Warning level)
    /// </summary>
    /// <param name="message">Nội dung log</param>
    /// <param name="args">Tham số bổ sung</param>
    void LogWarning(string message, params object[] args);

    /// <summary>
    /// Ghi log lỗi (Error level) kèm Exception
    /// </summary>
    /// <param name="exception">Exception object</param>
    /// <param name="message">Nội dung log</param>
    /// <param name="args">Tham số bổ sung</param>
    void LogError(Exception exception, string message, params object[] args);

    /// <summary>
    /// Ghi log debug (Debug level)
    /// </summary>
    /// <param name="message">Nội dung log</param>
    /// <param name="args">Tham số bổ sung</param>
    void LogDebug(string message, params object[] args);
}
