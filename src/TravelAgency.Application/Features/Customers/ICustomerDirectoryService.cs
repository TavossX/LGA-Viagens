using TravelAgency.Application.Common.Models;

namespace TravelAgency.Application.Features.Customers;

public interface ICustomerDirectoryService
{
    Task<PagedResult<CustomerSummaryDto>> GetAllAsync(
        CustomerQuery query,
        CancellationToken cancellationToken = default);
}
