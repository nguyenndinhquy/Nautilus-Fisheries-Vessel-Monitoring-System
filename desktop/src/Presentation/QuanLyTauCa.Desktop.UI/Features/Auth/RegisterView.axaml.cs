using System.Windows.Input;
using Avalonia.Controls;
using Avalonia.Input;

namespace QuanLyTauCa.Desktop.UI.Features.Auth
{
    public partial class RegisterView : UserControl
    {
        public RegisterView()
        {
            InitializeComponent();
        }

        private void UsernameTextBox_OnKeyDown(object? sender, KeyEventArgs e)
        {
            if (e.Key != Key.Enter)
            {
                return;
            }

            this.FindControl<TextBox>("PasswordTextBox")?.Focus();
            e.Handled = true;
        }

        private void PasswordTextBox_OnKeyDown(object? sender, KeyEventArgs e)
        {
            if (e.Key != Key.Enter)
            {
                return;
            }

            this.FindControl<TextBox>("ConfirmPasswordTextBox")?.Focus();
            e.Handled = true;
        }

        private void ConfirmPasswordTextBox_OnKeyDown(object? sender, KeyEventArgs e)
        {
            if (e.Key != Key.Enter)
            {
                return;
            }

            this.FindControl<TextBox>("EmailTextBox")?.Focus();
            e.Handled = true;
        }

        private void EmailTextBox_OnKeyDown(object? sender, KeyEventArgs e)
        {
            if (e.Key != Key.Enter)
            {
                return;
            }

            this.FindControl<TextBox>("PhoneTextBox")?.Focus();
            e.Handled = true;
        }

        private void PhoneTextBox_OnKeyDown(object? sender, KeyEventArgs e)
        {
            if (e.Key != Key.Enter)
            {
                return;
            }

            this.FindControl<TextBox>("FullNameTextBox")?.Focus();
            e.Handled = true;
        }

        private void FullNameTextBox_OnKeyDown(object? sender, KeyEventArgs e)
        {
            if (e.Key != Key.Enter)
            {
                return;
            }

            this.FindControl<ComboBox>("RoleComboBox")?.Focus();
            e.Handled = true;
        }

        private void RoleComboBox_OnKeyDown(object? sender, KeyEventArgs e)
        {
            if (e.Key != Key.Enter)
            {
                return;
            }

            if (DataContext is not RegisterViewModel viewModel)
            {
                return;
            }

            if (viewModel.RegisterCommand.CanExecute(null))
            {
                viewModel.RegisterCommand.Execute(null);
                e.Handled = true;
            }
        }
    }
}
