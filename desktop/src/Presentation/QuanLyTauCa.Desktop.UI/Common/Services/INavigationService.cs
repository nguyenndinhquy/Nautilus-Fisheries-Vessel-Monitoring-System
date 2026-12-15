namespace QuanLyTauCa.Desktop.UI.Common.Services;

public interface INavigationService
{
    void NavigateToLogin();
    void NavigateToRegister();
    void NavigateToForgotPassword();
    void NavigateToMain();
    void NavigateToVesselDetail(string? vesselId);
}
