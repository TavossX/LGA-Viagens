using Microsoft.EntityFrameworkCore;
using TravelAgency.Application.Features.Customer;
using TravelAgency.Infrastructure.Persistence;

namespace TravelAgency.Infrastructure.Services;

public sealed class CustomerAccountService(AppDbContext dbContext) : ICustomerAccountService
{
    private const string AnonymizedEmailSuffix = "@exemplo.invalid";

    public async Task<bool> AnonymizeAsync(
        Guid customerId,
        CancellationToken cancellationToken = default)
    {
        var account = await dbContext.CustomerAccounts
            .Include(x => x.Customer)
            .Include(x => x.RefreshTokens)
            .FirstOrDefaultAsync(x => x.CustomerId == customerId, cancellationToken);

        if (account is null)
            return false;

        if (account.Email.EndsWith(AnonymizedEmailSuffix, StringComparison.Ordinal))
            return true;

        account.Anonymize();
        account.Customer.Anonymize();

        var addresses = await dbContext.Addresses
            .Where(x => x.CustomerId == customerId)
            .ToListAsync(cancellationToken);

        dbContext.Addresses.RemoveRange(addresses);

        await dbContext.SaveChangesAsync(cancellationToken);
        return true;
    }
}
