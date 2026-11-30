namespace TravelAgency.Application.Features.Auth;

public interface IAuthService
{
    Task<LoginResponse?> StaffLoginAsync(
        StaffLoginRequest request,
        CancellationToken cancellationToken = default);

    Task<LoginResponse?> CustomerLoginAsync(
        CustomerLoginRequest request,
        CancellationToken cancellationToken = default);

    Task<LoginResponse?> RegisterCustomerAsync(
        CustomerRegisterRequest request,
        CancellationToken cancellationToken = default);
}
