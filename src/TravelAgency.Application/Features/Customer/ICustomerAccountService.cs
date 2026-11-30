namespace TravelAgency.Application.Features.Customer;

public interface ICustomerAccountService
{
    Task<bool> AnonymizeAsync(
        Guid customerId,
        CancellationToken cancellationToken = default);
}
