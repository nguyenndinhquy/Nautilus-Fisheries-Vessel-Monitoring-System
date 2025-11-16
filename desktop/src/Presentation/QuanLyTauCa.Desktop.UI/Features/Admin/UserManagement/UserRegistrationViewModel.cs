using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Net.Http;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;
using Avalonia.Threading;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Common.Interfaces.Services;
using QuanLyTauCa.Application.Common.Models;
using QuanLyTauCa.Desktop.UI.Common.Models;
using QuanLyTauCa.Desktop.UI.Common.Services;
using QuanLyTauCa.Desktop.UI.Common.Services.Models;
using QuanLyTauCa.Desktop.UI.Common.Validation;
using QuanLyTauCa.Desktop.UI.Common.ViewModels;
using ReactiveUI;

namespace QuanLyTauCa.Desktop.UI.Features.Admin.UserManagement;

public class UserRegistrationViewModel : ViewModelBase
{
    private static readonly Regex UsernameRegex = new("^[A-Z0-9-]{5,20}$", RegexOptions.Compiled | RegexOptions.CultureInvariant);
    private static readonly Regex PhoneRegex = new("^[+0-9-]{10,20}$", RegexOptions.Compiled | RegexOptions.CultureInvariant);
    private readonly IAuthService _authService; // For username/email checks
    private readonly IUserManagementService _userManagementService;
    private readonly ILoggingService _logger;
    private readonly IDialogService _dialogService;
    private readonly IUserRegistrationWorkflow _registrationWorkflow;

    private bool _isInitialized;
    private string? _notificationMessage;
    private string? _formErrorMessage;
    private string _searchKeyword = string.Empty;
    private FilterOption _selectedRoleFilter;
    private FilterOption _selectedStatusFilter;
    private RoleOption _selectedFormRole;
    private bool _newAccountIsActive = true;
    private string _newUsername = string.Empty;
    private string _newPassword = string.Empty;
    private string _confirmPassword = string.Empty;
    private string? _newEmail;
    private string? _newPhone;
    private bool _isEditMode;
    private string? _editingUserId;
    private int _currentPage = 1;
    private int _totalPages = 1;
    private int _totalItems;
    private int _pageSize = 10;
    private bool _isSubmitting;
    private bool _isPasswordVisible;
    private bool _isConfirmPasswordVisible;
    private string? _usernameError;
    private string? _emailError;
    private string? _phoneError;
    private string? _passwordError;
    private string? _confirmPasswordError;
    private string? _roleError;
    private string _newFullName = string.Empty;
    private string? _fullNameError;
    private ManagedUserRowViewModel? _selectedUser;

    public UserRegistrationViewModel(
        IAuthService authService,
        IUserManagementService userManagementService,
        ILoggingService logger,
        IDialogService dialogService,
        IUserRegistrationWorkflow registrationWorkflow)
    {
        _authService = authService;
        _userManagementService = userManagementService;
        _logger = logger;
        _dialogService = dialogService;
        _registrationWorkflow = registrationWorkflow;

        RoleFilters = new ObservableCollection<FilterOption>(new[]
        {
            FilterOption.All("Tất cả vai trò"),
            new FilterOption("Ngư dân", "fisherman"),
            new FilterOption("Chủ tàu", "fleet_owner"),
            new FilterOption("Cơ quan quản lý", "government"),
            new FilterOption("Quản trị viên", "admin")
        });

        StatusFilters = new ObservableCollection<FilterOption>(new[]
        {
            FilterOption.All("Tất cả trạng thái"),
            new FilterOption("Hoạt động", "active"),
            new FilterOption("Vô hiệu hóa", "inactive")
        });

        FormRoles = new ObservableCollection<RoleOption>(new RoleOption[]
        {
            new RoleOption("Ngư dân", "fisherman"),
            new RoleOption("Chủ tàu", "fleet_owner")
        });

        _selectedRoleFilter = RoleFilters.First();
        _selectedStatusFilter = StatusFilters.First();
        _selectedFormRole = FormRoles.First();

        Users = new ObservableCollection<ManagedUserRowViewModel>();
        Users.CollectionChanged += (_, _) =>
        {
            this.RaisePropertyChanged(nameof(PaginationLabel));
            this.RaisePropertyChanged(nameof(ShowEmptyState));
        };
        PageSizeOptions = new ObservableCollection<int>(new[] { 10, 20, 50 });
        PageNumbers = new ObservableCollection<int>(Enumerable.Range(1, 1));

        LoadUsersCommand = new AsyncCommand(LoadUsersAsync);
        RefreshCommand = new AsyncCommand(RefreshAsync);
        CreateOrUpdateCommand = new AsyncCommand(CreateOrUpdateAsync);
        ResetFormCommand = new AsyncCommand(ResetFormAsync);
        GenerateUsernameCommand = new AsyncCommand(GenerateUsernameAsync);
        ApplyFiltersCommand = new AsyncCommand(ApplyFiltersAsync);
        NextPageCommand = new AsyncCommand(NextPageAsync);
        PreviousPageCommand = new AsyncCommand(PreviousPageAsync);
        GoToPageCommand = new AsyncCommand<int>(GoToPageAsync);
        ChangePageSizeCommand = new AsyncCommand<int>(ChangePageSizeAsync);
        ResetPasswordCommand = new AsyncCommand<ManagedUserRowViewModel>(ResetPasswordAsync);
        ToggleStatusCommand = new AsyncCommand<ManagedUserRowViewModel>(ToggleStatusAsync);
        DeleteUserCommand = new AsyncCommand<ManagedUserRowViewModel>(DeleteUserAsync);
        EditUserCommand = new AsyncCommand<ManagedUserRowViewModel>(EditUserAsync);
    }

    public ObservableCollection<ManagedUserRowViewModel> Users { get; }
    public ObservableCollection<FilterOption> RoleFilters { get; }
    public ObservableCollection<FilterOption> StatusFilters { get; }
    public ObservableCollection<RoleOption> FormRoles { get; }
    public ObservableCollection<int> PageSizeOptions { get; }
    public ObservableCollection<int> PageNumbers { get; }

    public AsyncCommand LoadUsersCommand { get; }
    public AsyncCommand RefreshCommand { get; }
    public AsyncCommand CreateOrUpdateCommand { get; }
    public AsyncCommand ResetFormCommand { get; }
    public AsyncCommand GenerateUsernameCommand { get; }
    public AsyncCommand ApplyFiltersCommand { get; }
    public AsyncCommand NextPageCommand { get; }
    public AsyncCommand PreviousPageCommand { get; }
    public AsyncCommand<int> GoToPageCommand { get; }
    public AsyncCommand<int> ChangePageSizeCommand { get; }
    public AsyncCommand<ManagedUserRowViewModel> ResetPasswordCommand { get; }
    public AsyncCommand<ManagedUserRowViewModel> ToggleStatusCommand { get; }
    public AsyncCommand<ManagedUserRowViewModel> DeleteUserCommand { get; }
    public AsyncCommand<ManagedUserRowViewModel> EditUserCommand { get; }

    public new bool IsLoading
    {
        get => base.IsLoading;
        set
        {
            if (base.IsLoading == value) return;
            base.IsLoading = value;
            this.RaisePropertyChanged(nameof(IsLoading));
            this.RaisePropertyChanged(nameof(ShowEmptyState));
        }
    }

    public bool HasError => !string.IsNullOrEmpty(ErrorMessage);

    public string? NotificationMessage
    {
        get => _notificationMessage;
        private set
        {
            var changed = _notificationMessage != value;
            this.RaiseAndSetIfChanged(ref _notificationMessage, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(HasNotification));
            }
        }
    }

    public string? FormErrorMessage
    {
        get => _formErrorMessage;
        private set
        {
            var changed = _formErrorMessage != value;
            this.RaiseAndSetIfChanged(ref _formErrorMessage, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(HasFormError));
            }
        }
    }

    public bool HasNotification => !string.IsNullOrWhiteSpace(NotificationMessage);
    public bool HasFormError => !string.IsNullOrWhiteSpace(FormErrorMessage);

    public string SearchKeyword
    {
        get => _searchKeyword;
        set => this.RaiseAndSetIfChanged(ref _searchKeyword, value);
    }

    public FilterOption SelectedRoleFilter
    {
        get => _selectedRoleFilter;
        set
        {
            var changed = _selectedRoleFilter != value;
            this.RaiseAndSetIfChanged(ref _selectedRoleFilter, value);
            if (changed)
            {
                _ = ApplyFiltersAsync();
            }
        }
    }

    public FilterOption SelectedStatusFilter
    {
        get => _selectedStatusFilter;
        set
        {
            var changed = _selectedStatusFilter != value;
            this.RaiseAndSetIfChanged(ref _selectedStatusFilter, value);
            if (changed)
            {
                _ = ApplyFiltersAsync();
            }
        }
    }

    public RoleOption SelectedFormRole
    {
        get => _selectedFormRole;
        set => this.RaiseAndSetIfChanged(ref _selectedFormRole, value);
    }

    public bool NewAccountIsActive
    {
        get => _newAccountIsActive;
        set => this.RaiseAndSetIfChanged(ref _newAccountIsActive, value);
    }

    public string NewUsername
    {
        get => _newUsername;
        set => this.RaiseAndSetIfChanged(ref _newUsername, value);
    }

    public string NewPassword
    {
        get => _newPassword;
        set
        {
            var changed = _newPassword != value;
            this.RaiseAndSetIfChanged(ref _newPassword, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(IsCopyPasswordEnabled));
                this.RaisePropertyChanged(nameof(CanSubmitForm));
            }
        }
    }

    public string ConfirmPassword
    {
        get => _confirmPassword;
        set
        {
            var changed = _confirmPassword != value;
            this.RaiseAndSetIfChanged(ref _confirmPassword, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(CanSubmitForm));
            }
        }
    }

    public string? NewEmail
    {
        get => _newEmail;
        set => this.RaiseAndSetIfChanged(ref _newEmail, value);
    }

    public string? NewPhone
    {
        get => _newPhone;
        set => this.RaiseAndSetIfChanged(ref _newPhone, value);
    }

    public bool IsEditMode
    {
        get => _isEditMode;
        private set
        {
            var changed = _isEditMode != value;
            this.RaiseAndSetIfChanged(ref _isEditMode, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(FormTitle));
                this.RaisePropertyChanged(nameof(PrimaryButtonText));
                this.RaisePropertyChanged(nameof(SecondaryButtonText));
                this.RaisePropertyChanged(nameof(IsUsernameEnabled));
                this.RaisePropertyChanged(nameof(FormRoleIsEnabled));
                this.RaisePropertyChanged(nameof(IsPasswordEditable));
                this.RaisePropertyChanged(nameof(ShowPasswordFields));
                this.RaisePropertyChanged(nameof(CanSubmitForm));
            }
        }
    }

    public bool IsSubmitting
    {
        get => _isSubmitting;
        private set
        {
            var changed = _isSubmitting != value;
            this.RaiseAndSetIfChanged(ref _isSubmitting, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(CanSubmitForm));
            }
        }
    }

    public string FormTitle => IsEditMode ? "Cập nhật tài khoản" : "Tạo tài khoản mới";
    public string PrimaryButtonText => IsEditMode ? "Lưu thay đổi" : "Tạo";
    public string SecondaryButtonText => IsEditMode ? "Hủy" : "Xóa trắng";
    public bool IsUsernameEnabled => !IsEditMode;
    public bool FormRoleIsEnabled => !IsEditMode;
    public bool IsPasswordEditable => !IsEditMode;
    public bool ShowPasswordFields => !IsEditMode;
    public bool IsCopyPasswordEnabled => !string.IsNullOrWhiteSpace(NewPassword);
    public bool CanSubmitForm => !IsSubmitting && (IsEditMode || (ShowPasswordFields && IsFormPasswordFilled));

    private bool IsFormPasswordFilled => !string.IsNullOrWhiteSpace(NewPassword) && !string.IsNullOrWhiteSpace(ConfirmPassword);

    public bool IsPasswordVisible
    {
        get => _isPasswordVisible;
        set
        {
            var changed = _isPasswordVisible != value;
            this.RaiseAndSetIfChanged(ref _isPasswordVisible, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(PasswordChar));
            }
        }
    }

    public char PasswordChar => _isPasswordVisible ? '\0' : '●';

    public bool IsConfirmPasswordVisible
    {
        get => _isConfirmPasswordVisible;
        set
        {
            var changed = _isConfirmPasswordVisible != value;
            this.RaiseAndSetIfChanged(ref _isConfirmPasswordVisible, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(ConfirmPasswordChar));
            }
        }
    }

    public char ConfirmPasswordChar => _isConfirmPasswordVisible ? '\0' : '●';

    public string? UsernameError
    {
        get => _usernameError;
        private set
        {
            var changed = _usernameError != value;
            this.RaiseAndSetIfChanged(ref _usernameError, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(HasUsernameError));
            }
        }
    }

    public string? EmailError
    {
        get => _emailError;
        private set
        {
            var changed = _emailError != value;
            this.RaiseAndSetIfChanged(ref _emailError, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(HasEmailError));
            }
        }
    }

    public string? PhoneError
    {
        get => _phoneError;
        private set
        {
            var changed = _phoneError != value;
            this.RaiseAndSetIfChanged(ref _phoneError, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(HasPhoneError));
            }
        }
    }

    public string? PasswordError
    {
        get => _passwordError;
        private set
        {
            var changed = _passwordError != value;
            this.RaiseAndSetIfChanged(ref _passwordError, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(HasPasswordError));
            }
        }
    }

    public string? ConfirmPasswordError
    {
        get => _confirmPasswordError;
        private set
        {
            var changed = _confirmPasswordError != value;
            this.RaiseAndSetIfChanged(ref _confirmPasswordError, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(HasConfirmPasswordError));
            }
        }
    }

    public string? RoleError
    {
        get => _roleError;
        private set
        {
            var changed = _roleError != value;
            this.RaiseAndSetIfChanged(ref _roleError, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(HasRoleError));
            }
        }
    }

    public string NewFullName
    {
        get => _newFullName;
        set => this.RaiseAndSetIfChanged(ref _newFullName, value);
    }

    public string? FullNameError
    {
        get => _fullNameError;
        private set
        {
            var changed = _fullNameError != value;
            this.RaiseAndSetIfChanged(ref _fullNameError, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(HasFullNameError));
            }
        }
    }

    public bool HasUsernameError => !string.IsNullOrWhiteSpace(UsernameError);
    public bool HasEmailError => !string.IsNullOrWhiteSpace(EmailError);
    public bool HasPhoneError => !string.IsNullOrWhiteSpace(PhoneError);
    public bool HasPasswordError => !string.IsNullOrWhiteSpace(PasswordError);
    public bool HasConfirmPasswordError => !string.IsNullOrWhiteSpace(ConfirmPasswordError);
    public bool HasRoleError => !string.IsNullOrWhiteSpace(RoleError);
    public bool HasFullNameError => !string.IsNullOrWhiteSpace(FullNameError);

    public ManagedUserRowViewModel? SelectedUser
    {
        get => _selectedUser;
        set
        {
            var changed = _selectedUser != value;
            this.RaiseAndSetIfChanged(ref _selectedUser, value);
            if (changed && value != null)
            {
                PopulateFormFromUser(value);
            }
        }
    }

    public int CurrentPage
    {
        get => _currentPage;
        private set
        {
            var changed = _currentPage != value;
            this.RaiseAndSetIfChanged(ref _currentPage, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(PaginationLabel));
                UpdatePageNumbers();
            }
        }
    }

    public int TotalPages
    {
        get => _totalPages;
        private set
        {
            var changed = _totalPages != value;
            this.RaiseAndSetIfChanged(ref _totalPages, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(PaginationLabel));
                UpdatePageNumbers();
            }
        }
    }

    public int TotalItems
    {
        get => _totalItems;
        private set
        {
            var changed = _totalItems != value;
            this.RaiseAndSetIfChanged(ref _totalItems, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(PaginationLabel));
            }
        }
    }

    public int PageSize
    {
        get => _pageSize;
        private set
        {
            var changed = _pageSize != value;
            this.RaiseAndSetIfChanged(ref _pageSize, value);
            if (changed)
            {
                this.RaisePropertyChanged(nameof(PaginationLabel));
            }
        }
    }

    public string PaginationLabel => $"Hiển thị {Users.Count} / {TotalItems} tài khoản";
    public bool CanGoToPreviousPage => CurrentPage > 1;
    public bool CanGoToNextPage => CurrentPage < TotalPages;
    public bool ShowEmptyState => !IsLoading && !HasError && Users.Count == 0;

    public async Task InitializeAsync()
    {
        if (_isInitialized)
        {
            return;
        }

        _isInitialized = true;
        await LoadUsersAsync();
    }

    private async Task LoadUsersAsync()
    {
        if (IsLoading)
        {
            return;
        }

        try
        {
            _logger.LogInformation("=== START LoadUsersAsync ===");
            IsLoading = true;
            ErrorMessage = null;
            NotificationMessage = null;

            var query = new AdminUserQueryParameters
            {
                Page = CurrentPage,
                Limit = PageSize,
                Role = NormalizeFilterValue(SelectedRoleFilter.ApiValue),
                Status = NormalizeFilterValue(SelectedStatusFilter.ApiValue),
                Search = string.IsNullOrWhiteSpace(SearchKeyword) ? null : SearchKeyword.Trim()
            };

            _logger.LogInformation(
                "Loading managed users with Page={Page}, Limit={Limit}, Role={Role}, Status={Status}, Search='{Search}'",
                query.Page,
                query.Limit,
                query.Role ?? "<null>",
                query.Status ?? "<null>",
                query.Search ?? string.Empty);

            var response = await _userManagementService.GetManagedUsersAsync(query, CancellationToken.None); // TODO: Pass actual CancellationToken

            _logger.LogInformation(
                "Managed users response Success={Success}, DataNull={DataNull}, Message={Message}",
                response.Success,
                response.Data == null,
                response.Message ?? "<null>");

            if (response.Success && response.Data is { } data)
            {
                _logger.LogInformation(
                    "Managed users payload: Users={UserCount}, Total={Total}, Page={Page}, TotalPages={TotalPages}",
                    data.Users.Count,
                    data.Total,
                    data.Page,
                    data.TotalPages);
                if (data.Users.Count > 0)
                {
                    var sample = data.Users[0];
                    _logger.LogInformation(
                        "Sample user -> Username={Username}, FullName={FullName}, Role={Role}, IsActive={IsActive}",
                        sample.Username,
                        sample.FullName ?? "<null>",
                        sample.Role,
                        sample.IsActive);
                }
                await UpdateUserCollectionAsync(data);
            }
            else
            {
                var message = response.Message ?? "Không thể lấy danh sách người dùng.";
                throw new InvalidOperationException(message);
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to load managed users");
            ErrorMessage = ex is HttpRequestException
                ? ex.Message
                : "Không thể tải danh sách tài khoản. Vui lòng thử lại.";
        }
        finally
        {
            IsLoading = false;
            _logger.LogInformation("=== END LoadUsersAsync ===");
        }
    }

    private async Task UpdateUserCollectionAsync(ManagedUserListData data)
    {
    await Dispatcher.UIThread.InvokeAsync(() =>
        {
            Users.Clear();
            foreach (var user in data.Users)
            {
                Users.Add(new ManagedUserRowViewModel(user));
            }

            TotalItems = data.Total;
            TotalPages = Math.Max(data.TotalPages, 1);
            CurrentPage = Math.Min(Math.Max(data.Page, 1), TotalPages);

            this.RaisePropertyChanged(nameof(CanGoToPreviousPage));
            this.RaisePropertyChanged(nameof(CanGoToNextPage));
            this.RaisePropertyChanged(nameof(ShowEmptyState));
            this.RaisePropertyChanged(nameof(PaginationLabel));
            _logger.LogInformation(
                "Users collection now has {UserCount} items (TotalItems={TotalItems}, CurrentPage={CurrentPage})",
                Users.Count,
                TotalItems,
                CurrentPage);
            UpdatePageNumbers();
        });
    }

    private async Task RefreshAsync()
    {
        await Dispatcher.UIThread.InvokeAsync(() =>
        {
            SelectedUser = null;
            CurrentPage = 1;
        });
        await LoadUsersAsync();
    }

    private async Task CreateOrUpdateAsync()
    {
        if (IsSubmitting)
        {
            return;
        }

        ClearFormErrors();

        try
        {
            if (IsEditMode)
            {
                if (string.IsNullOrEmpty(_editingUserId))
                {
                    FormErrorMessage = "Không tìm thấy tài khoản cần chỉnh sửa.";
                    return;
                }

                if (!ValidateEditFormFields())
                {
                    FormErrorMessage = "Vui lòng kiểm tra lại các thông tin đã nhập.";
                    return;
                }

                IsSubmitting = true;
                await UpdateUserAsync();
            }
            else
            {
                if (!ValidateCreateFormFields())
                {
                    FormErrorMessage = "Vui lòng kiểm tra lại các thông tin đã nhập.";
                    return;
                }

                var form = BuildRegistrationForm();
                var validationResult = await _registrationWorkflow.ValidateAsync(form, includeUniquenessChecks: true);

                ApplyValidationResult(validationResult);

                if (!validationResult.IsValid)
                {
                    FormErrorMessage = validationResult.SummaryError ?? "Vui lòng kiểm tra lại các thông tin đã nhập.";
                    return;
                }

                IsSubmitting = true;
                await CreateUserAsync(form);
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error while submitting managed user form");
            FormErrorMessage = ex.Message;
        }
        finally
        {
            IsSubmitting = false;
        }
    }

    private async Task CreateUserAsync(UserRegistrationForm form)
    {
        var request = new CreateManagedUserRequest
        {
            Username = form.Username.Trim(),
            FullName = form.FullName?.Trim() ?? string.Empty,
            Email = string.IsNullOrWhiteSpace(form.Email) ? null : form.Email.Trim(),
            Phone = string.IsNullOrWhiteSpace(form.Phone) ? null : form.Phone.Trim(),
            Role = form.Role,
            IsActive = form.IsActive
        };

        var response = await _userManagementService.CreateManagedUserAsync(request, CancellationToken.None); // TODO: Pass actual CancellationToken
        if (!response.Success || response.Data is null)
        {
            throw new InvalidOperationException(response.Message ?? "Không thể tạo tài khoản.");
        }

        var temporaryPassword = string.IsNullOrWhiteSpace(response.Data.TemporaryPassword)
            ? form.Password
            : response.Data.TemporaryPassword;

        await _dialogService.ShowTemporaryPasswordAsync(response.Data.Username, temporaryPassword);
        NotificationMessage = "Tạo tài khoản thành công.";

        await ResetFormAsync();
        await RefreshAsync();
    }

    private async Task UpdateUserAsync()
    {
        var currentUser = Users.FirstOrDefault(x => x.UserId == _editingUserId);
        var normalizedEmail = string.IsNullOrWhiteSpace(NewEmail) ? null : NewEmail.Trim();
        var normalizedPhone = string.IsNullOrWhiteSpace(NewPhone) ? null : NewPhone.Trim();
        var normalizedFullName = (NewFullName ?? string.Empty).Trim();
        var statusChanged = currentUser is null || currentUser.IsActive != NewAccountIsActive;

        var request = new UpdateManagedUserRequest
        {
            Email = currentUser?.Email == normalizedEmail ? null : normalizedEmail,
            Phone = currentUser?.Phone == normalizedPhone ? null : normalizedPhone,
            FullName = currentUser?.FullName == normalizedFullName ? null : normalizedFullName,
            IsActive = statusChanged ? NewAccountIsActive : null
        };

        if (request.Email is null && request.Phone is null && request.FullName is null && request.IsActive is null)
        {
            NotificationMessage = "Không có thay đổi để cập nhật.";
            return;
        }

        var response = await _userManagementService.UpdateManagedUserAsync(_editingUserId!, request, CancellationToken.None); // TODO: Pass actual CancellationToken
        if (!response.Success || response.Data is null)
        {
            throw new InvalidOperationException(response.Message ?? "Không thể cập nhật tài khoản.");
        }

        var target = Users.FirstOrDefault(x => x.UserId == response.Data.UserId);
        target?.UpdateFromDto(response.Data);

        NotificationMessage = "Cập nhật tài khoản thành công.";
        await ResetFormAsync();
        await RefreshAsync();
    }

    private void ClearFormErrors()
    {
        UsernameError = null;
        EmailError = null;
        PhoneError = null;
        PasswordError = null;
        ConfirmPasswordError = null;
        RoleError = null;
        FullNameError = null;
        FormErrorMessage = null;
    }

    private bool ValidateCreateFormFields()
    {
        var usernameError = UserRegistrationRules.ValidateUsername(NewUsername);
        UsernameError = usernameError;

        var roleError = UserRegistrationRules.ValidateRole(SelectedFormRole?.ApiValue);
        RoleError = roleError;

        var passwordError = UserRegistrationRules.ValidatePassword(NewPassword);
        PasswordError = passwordError;

        var confirmPasswordError = UserRegistrationRules.ValidateConfirmPassword(NewPassword, ConfirmPassword);
        ConfirmPasswordError = confirmPasswordError;

        var emailError = UserRegistrationRules.ValidateEmail(NewEmail);
        EmailError = emailError;

        var phoneError = UserRegistrationRules.ValidatePhone(NewPhone);
        PhoneError = phoneError;

     var fullNameError = UserRegistrationRules.ValidateFullName(NewFullName);
     FullNameError = fullNameError;

        return string.IsNullOrWhiteSpace(usernameError)
               && string.IsNullOrWhiteSpace(roleError)
               && string.IsNullOrWhiteSpace(passwordError)
               && string.IsNullOrWhiteSpace(confirmPasswordError)
         && string.IsNullOrWhiteSpace(emailError)
         && string.IsNullOrWhiteSpace(phoneError)
         && string.IsNullOrWhiteSpace(fullNameError);
    }

    private bool ValidateEditFormFields()
    {
        var emailError = UserRegistrationRules.ValidateEmail(NewEmail);
        EmailError = emailError;

        var phoneError = UserRegistrationRules.ValidatePhone(NewPhone);
        PhoneError = phoneError;

        var fullNameError = UserRegistrationRules.ValidateFullName(NewFullName);
        FullNameError = fullNameError;

        if (!string.IsNullOrWhiteSpace(NewPassword) || !string.IsNullOrWhiteSpace(ConfirmPassword))
        {
            PasswordError = UserRegistrationRules.ValidatePassword(NewPassword);
            ConfirmPasswordError = UserRegistrationRules.ValidateConfirmPassword(NewPassword, ConfirmPassword);
        }
        else
        {
            PasswordError = null;
            ConfirmPasswordError = null;
        }

        return string.IsNullOrWhiteSpace(emailError)
               && string.IsNullOrWhiteSpace(phoneError)
               && string.IsNullOrWhiteSpace(fullNameError)
               && string.IsNullOrWhiteSpace(PasswordError)
               && string.IsNullOrWhiteSpace(ConfirmPasswordError);
    }

    private UserRegistrationForm BuildRegistrationForm()
    {
        var normalizedUsername = (NewUsername ?? string.Empty).Trim().ToUpperInvariant();

        return new UserRegistrationForm
        {
            Username = normalizedUsername,
            Password = NewPassword,
            ConfirmPassword = ConfirmPassword,
            Email = (NewEmail ?? string.Empty).Trim(),
            Phone = (NewPhone ?? string.Empty).Trim(),
            FullName = (NewFullName ?? string.Empty).Trim(),
            Role = SelectedFormRole?.ApiValue ?? string.Empty,
            IsActive = NewAccountIsActive
        };
    }

    private void ApplyValidationResult(UserRegistrationValidationResult? validationResult)
    {
        if (validationResult is null)
        {
            return;
        }

        UsernameError = validationResult.UsernameError;
        PasswordError = validationResult.PasswordError;
        ConfirmPasswordError = validationResult.ConfirmPasswordError;
        EmailError = validationResult.EmailError;
        PhoneError = validationResult.PhoneError;
        FullNameError = validationResult.FullNameError;
        RoleError = validationResult.RoleError;

        if (!string.IsNullOrWhiteSpace(validationResult.SummaryError))
        {
            FormErrorMessage = validationResult.SummaryError;
        }
    }

    private void PopulateFormFromUser(ManagedUserRowViewModel user)
    {
        void Apply()
        {
            ClearFormErrors();
            IsEditMode = true;
            _editingUserId = user.UserId;
            NewUsername = user.Username;
            NewEmail = user.Email ?? string.Empty;
            NewPhone = user.Phone ?? string.Empty;
            NewFullName = user.FullName ?? string.Empty;
            NewAccountIsActive = user.IsActive;
            SelectedFormRole = FormRoles.FirstOrDefault(x => x.ApiValue == user.Role) ?? FormRoles.First();
            NewPassword = string.Empty;
            ConfirmPassword = string.Empty;
            IsPasswordVisible = false;
            IsConfirmPasswordVisible = false;
        }

        if (Dispatcher.UIThread.CheckAccess())
        {
            Apply();
        }
        else
        {
            Dispatcher.UIThread.Post(Apply);
        }

        NotificationMessage = $"Đang chỉnh sửa tài khoản {user.Username}.";
    }

    private async Task GenerateUsernameAsync()
    {
        try
        {
            var prefix = SelectedFormRole?.ApiValue switch
            {
                "fisherman" => "FS",
                "fleet_owner" => "FO",
                "government" => "GV",
                "admin" => "AD",
                _ => "TG"
            };

            var generated = await _registrationWorkflow.GenerateUsernameAsync(prefix);
            await Dispatcher.UIThread.InvokeAsync(() =>
            {
                NewUsername = generated;
                NotificationMessage = "Đã tạo mã tàu tự động.";
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to generate username");
            FormErrorMessage = "Không thể tạo mã tàu tự động. Vui lòng thử lại.";
        }
    }

    private async Task ResetFormAsync()
    {
        if (IsEditMode)
        {
            IsEditMode = false;
            _editingUserId = null;
        }

        ClearFormErrors();
        await Dispatcher.UIThread.InvokeAsync(() =>
        {
            SelectedUser = null;
            NewUsername = string.Empty;
            NewPassword = string.Empty;
            ConfirmPassword = string.Empty;
            NewEmail = string.Empty;
            NewPhone = string.Empty;
            NewFullName = string.Empty;
            SelectedFormRole = FormRoles.First();
            NewAccountIsActive = true;
            IsPasswordVisible = false;
            IsConfirmPasswordVisible = false;
        });
        NotificationMessage = null;
    }

    private async Task ApplyFiltersAsync()
    {
        if (!_isInitialized)
        {
            return;
        }

        CurrentPage = 1;
        await LoadUsersAsync();
    }

    private async Task NextPageAsync()
    {
        if (CurrentPage >= TotalPages)
        {
            return;
        }

        CurrentPage += 1;
        await LoadUsersAsync();
    }

    private async Task PreviousPageAsync()
    {
        if (CurrentPage <= 1)
        {
            return;
        }

        CurrentPage -= 1;
        await LoadUsersAsync();
    }

    private async Task GoToPageAsync(int page)
    {
        if (page < 1 || page > TotalPages || page == CurrentPage)
        {
            return;
        }

        CurrentPage = page;
        await LoadUsersAsync();
    }

    private async Task ChangePageSizeAsync(int size)
    {
        if (size == PageSize)
        {
            return;
        }

        PageSize = size;
        CurrentPage = 1;
        await LoadUsersAsync();
    }

    private async Task ResetPasswordAsync(ManagedUserRowViewModel? user)
    {
        if (user is null)
        {
            return;
        }

        try
        {
            FormErrorMessage = null;

            var confirm = await _dialogService.ShowConfirmationAsync(
                "Đặt lại mật khẩu",
                $"Bạn có chắc chắn muốn tạo mật khẩu mới cho tài khoản {user.Username}?",
                "Đặt lại",
                "Hủy");

            if (!confirm)
            {
                return;
            }

            var response = await _userManagementService.ResetManagedUserPasswordAsync(user.UserId, CancellationToken.None); // TODO: Pass actual CancellationToken
            if (!response.Success || response.Data is null)
            {
                throw new InvalidOperationException(response.Message ?? "Không thể đặt lại mật khẩu.");
            }

            await _dialogService.ShowTemporaryPasswordAsync(response.Data.Username, response.Data.TemporaryPassword);
            NotificationMessage = "Đặt lại mật khẩu thành công.";
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to reset password for managed user {UserId}", user.UserId);
            NotificationMessage = null;
            FormErrorMessage = ex is HttpRequestException
                ? ex.Message
                : "Không thể đặt lại mật khẩu. Vui lòng thử lại.";
        }
    }

    private async Task ToggleStatusAsync(ManagedUserRowViewModel? user)
    {
        if (user is null)
        {
            return;
        }

        try
        {
            FormErrorMessage = null;

            var newStatus = !user.IsActive;
            var actionText = newStatus ? "kích hoạt" : "vô hiệu hóa";
            var confirm = await _dialogService.ShowConfirmationAsync(
                "Thay đổi trạng thái",
                $"Bạn muốn {actionText} tài khoản {user.Username}?",
                "Xác nhận",
                "Hủy");

            if (!confirm)
            {
                return;
            }

            var response = await _userManagementService.UpdateManagedUserStatusAsync(user.UserId, new UpdateManagedUserStatusRequest
            {
                IsActive = newStatus
            }, CancellationToken.None); // TODO: Pass actual CancellationToken

            if (!response.Success || response.Data is null)
            {
                throw new InvalidOperationException(response.Message ?? "Không thể cập nhật trạng thái.");
            }

            user.UpdateFromDto(response.Data);
            NotificationMessage = "Cập nhật trạng thái tài khoản thành công.";
            this.RaisePropertyChanged(nameof(Users));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to toggle status for managed user {UserId}", user.UserId);
            NotificationMessage = null;
            FormErrorMessage = ex is HttpRequestException
                ? ex.Message
                : "Không thể cập nhật trạng thái tài khoản. Vui lòng thử lại.";
        }
    }

    private async Task DeleteUserAsync(ManagedUserRowViewModel? user)
    {
        if (user is null)
        {
            return;
        }

        try
        {
            FormErrorMessage = null;

            var confirm = await _dialogService.ShowConfirmationAsync(
                "Xóa tài khoản",
                $"Xóa tài khoản {user.Username}? Hành động không thể hoàn tác.",
                "Xóa",
                "Hủy");

            if (!confirm)
            {
                return;
            }

            await _userManagementService.DeleteManagedUserAsync(user.UserId, CancellationToken.None); // TODO: Pass actual CancellationToken
            NotificationMessage = "Xóa tài khoản thành công.";
            await RefreshAsync();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to delete managed user {UserId}", user.UserId);
            NotificationMessage = null;
            FormErrorMessage = ex is HttpRequestException
                ? ex.Message
                : "Không thể xóa tài khoản. Vui lòng thử lại.";
        }
    }

    private Task EditUserAsync(ManagedUserRowViewModel? user)
    {
        if (user is null)
        {
            return Task.CompletedTask;
        }

        SelectedUser = user;
        return Task.CompletedTask;
    }

    private static string? NormalizeFilterValue(string? value)
    {
        if (string.IsNullOrWhiteSpace(value) || value.Equals("all", StringComparison.OrdinalIgnoreCase))
        {
            return null;
        }

        return value;
    }

    private void UpdatePageNumbers()
    {
        PageNumbers.Clear();

        var start = Math.Max(1, CurrentPage - 2);
        var end = Math.Min(TotalPages, start + 4);
        start = Math.Max(1, end - 4);

        for (var i = start; i <= end; i++)
        {
            PageNumbers.Add(i);
        }

        this.RaisePropertyChanged(nameof(CanGoToNextPage));
        this.RaisePropertyChanged(nameof(CanGoToPreviousPage));
    }
}

public sealed class FilterOption
{
    public FilterOption(string displayName, string apiValue)
    {
        DisplayName = displayName;
        ApiValue = apiValue;
    }

    public string DisplayName { get; }
    public string ApiValue { get; }

    public static FilterOption All(string displayName) => new(displayName, "all");

    public override string ToString() => DisplayName;
}

public sealed class RoleOption
{
    public RoleOption(string displayName, string apiValue)
    {
        DisplayName = displayName;
        ApiValue = apiValue;
    }

    public string DisplayName { get; }
    public string ApiValue { get; }

    public override string ToString() => DisplayName;
}

public class ManagedUserRowViewModel : ReactiveObject
{
    public ManagedUserRowViewModel(ManagedUserDto dto)
    {
        UpdateFromDto(dto);
    }

    public string UserId { get; private set; } = string.Empty;
    public string Username { get; private set; } = string.Empty;
    public string? FullName { get; private set; }
    public string? Email { get; private set; }
    public string? Phone { get; private set; }
    public string Role { get; private set; } = string.Empty;
    public bool IsActive { get; private set; }
    public DateTime CreatedAt { get; private set; }
    public DateTime? UpdatedAt { get; private set; }

    public string RoleDisplay => Role switch
    {
        "admin" => "Quản trị viên",
        "government" => "Cơ quan quản lý",
        "fleet_owner" => "Chủ tàu",
        "fisherman" => "Ngư dân",
        _ => Role
    };

    public string StatusDisplay => IsActive ? "Hoạt động" : "Vô hiệu hóa";
    public string CreatedAtDisplay => CreatedAt.ToLocalTime().ToString("dd/MM/yyyy HH:mm");
    public string UpdatedAtDisplay => UpdatedAt?.ToLocalTime().ToString("dd/MM/yyyy HH:mm") ?? "--";

    public void UpdateFromDto(ManagedUserDto dto)
    {
        UserId = dto.UserId;
        Username = dto.Username;
        FullName = dto.FullName;
        Email = dto.Email;
        Phone = dto.Phone;
        Role = dto.Role;
        IsActive = dto.IsActive;
        CreatedAt = dto.CreatedAt;
        UpdatedAt = dto.UpdatedAt;

        this.RaisePropertyChanged(nameof(Email));
        this.RaisePropertyChanged(nameof(FullName));
        this.RaisePropertyChanged(nameof(Phone));
        this.RaisePropertyChanged(nameof(Role));
        this.RaisePropertyChanged(nameof(IsActive));
        this.RaisePropertyChanged(nameof(CreatedAt));
        this.RaisePropertyChanged(nameof(UpdatedAt));
        this.RaisePropertyChanged(nameof(RoleDisplay));
        this.RaisePropertyChanged(nameof(StatusDisplay));
        this.RaisePropertyChanged(nameof(CreatedAtDisplay));
        this.RaisePropertyChanged(nameof(UpdatedAtDisplay));
    }
}
