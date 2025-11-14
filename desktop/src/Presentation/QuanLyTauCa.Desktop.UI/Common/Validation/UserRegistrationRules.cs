using System;
using System.Text.RegularExpressions;
namespace QuanLyTauCa.Desktop.UI.Common.Validation;

public static class UserRegistrationRules
{
    private static readonly Regex PhoneRegex = new("^[+0-9-]{10,20}$", RegexOptions.Compiled | RegexOptions.CultureInvariant);

    public static string? ValidateUsername(string? username)
    {
        if (string.IsNullOrWhiteSpace(username))
        {
            return "Tên đăng nhập không được để trống";
        }

        var trimmed = username.Trim();
        if (trimmed.Length < 3)
        {
            return "Tên đăng nhập phải có ít nhất 3 ký tự";
        }

        if (trimmed.Length > 50)
        {
            return "Tên đăng nhập không được quá 50 ký tự";
        }

        return null;
    }

    public static string? ValidateEmail(string? email)
    {
        if (string.IsNullOrWhiteSpace(email))
        {
            return "Email không được để trống";
        }

        var trimmed = email.Trim();
        if (!trimmed.Contains('@') || !trimmed.Contains('.'))
        {
            return "Email không hợp lệ";
        }

        return null;
    }

    public static string? ValidatePhone(string? phone)
    {
        if (string.IsNullOrWhiteSpace(phone))
        {
            return "Số điện thoại không được để trống";
        }

        var normalized = phone.Replace(" ", string.Empty);
        if (!PhoneRegex.IsMatch(normalized))
        {
            return "Số điện thoại không hợp lệ";
        }

        return null;
    }

    public static string? ValidatePassword(string? password)
    {
        if (string.IsNullOrWhiteSpace(password))
        {
            return "Mật khẩu không được để trống";
        }

        if (password.Length < 8)
        {
            return "Mật khẩu phải có ít nhất 8 ký tự";
        }

        if (password.Length > 100)
        {
            return "Mật khẩu không được quá 100 ký tự";
        }

        return null;
    }

    public static string? ValidateConfirmPassword(string? password, string? confirmPassword)
    {
        if (string.IsNullOrWhiteSpace(confirmPassword))
        {
            return "Vui lòng xác nhận mật khẩu";
        }

        if (!string.Equals(password, confirmPassword, StringComparison.Ordinal))
        {
            return "Mật khẩu xác nhận không khớp";
        }

        return null;
    }

    public static string? ValidateRole(string? roleValue)
    {
        if (string.IsNullOrWhiteSpace(roleValue))
        {
            return "Vui lòng chọn vai trò";
        }

        return null;
    }

    public static string? ValidateFullName(string? fullName)
    {
        if (string.IsNullOrWhiteSpace(fullName))
        {
            return "Họ và tên không được để trống";
        }

        if (fullName.Trim().Length < 2)
        {
            return "Họ và tên phải có ít nhất 2 ký tự";
        }

        return null;
    }
}
