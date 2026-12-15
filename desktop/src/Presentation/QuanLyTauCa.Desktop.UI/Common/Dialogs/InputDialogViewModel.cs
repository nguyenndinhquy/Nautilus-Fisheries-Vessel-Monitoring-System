using System;
using CommunityToolkit.Mvvm.ComponentModel;

namespace QuanLyTauCa.Desktop.UI.Common.Dialogs;

/// <summary>
/// ViewModel for input dialog (approval notes, rejection reason, etc.)
/// </summary>
public partial class InputDialogViewModel : ObservableObject
{
    [ObservableProperty]
    private string _title = string.Empty;

    [ObservableProperty]
    private string _message = string.Empty;

    [ObservableProperty]
    private string _inputText = string.Empty;

    [ObservableProperty]
    private string _placeholder = string.Empty;

    [ObservableProperty]
    private bool _isRequired;

    [ObservableProperty]
    private string? _validationError;

    [ObservableProperty]
    private int _maxLength = 500;

    /// <summary>
    /// Validate input based on requirements
    /// </summary>
    public bool Validate()
    {
        ValidationError = null;

        if (IsRequired && string.IsNullOrWhiteSpace(InputText))
        {
            ValidationError = "Trường này là bắt buộc";
            return false;
        }

        if (!string.IsNullOrWhiteSpace(InputText) && InputText.Length > MaxLength)
        {
            ValidationError = $"Vượt quá giới hạn {MaxLength} ký tự";
            return false;
        }

        return true;
    }

    partial void OnInputTextChanged(string value)
    {
        // Clear validation error when user types
        if (!string.IsNullOrWhiteSpace(ValidationError))
        {
            ValidationError = null;
        }
    }
}
