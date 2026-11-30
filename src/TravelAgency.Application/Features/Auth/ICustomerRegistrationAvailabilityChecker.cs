namespace TravelAgency.Application.Features.Auth;

public interface ICustomerRegistrationAvailabilityChecker
{
    Task<bool> IsEmailAvailableAsync(
        string email,
        CancellationToken cancellationToken = default);

    Task<bool> IsCpfAvailableAsync(
        string cpf,
        CancellationToken cancellationToken = default);
}
