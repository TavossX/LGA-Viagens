using Microsoft.EntityFrameworkCore;
using TravelAgency.Application.Common.Validation;
using TravelAgency.Application.Features.Auth;
using TravelAgency.Infrastructure.Persistence;

namespace TravelAgency.Infrastructure.Services;

public sealed class CustomerRegistrationAvailabilityChecker(AppDbContext dbContext)
    : ICustomerRegistrationAvailabilityChecker
{
    public async Task<bool> IsEmailAvailableAsync(
        string email,
        CancellationToken cancellationToken = default)
    {
        var normalizedEmail = email.Trim().ToLowerInvariant();

        if (normalizedEmail.Length == 0)
            return true;

        var accountExists = await dbContext.CustomerAccounts
            .AnyAsync(x => x.Email == normalizedEmail, cancellationToken);

        if (accountExists)
            return false;

        return !await dbContext.Customers
            .AnyAsync(x => x.Email == normalizedEmail, cancellationToken);
    }

    public async Task<bool> IsCpfAvailableAsync(
        string cpf,
        CancellationToken cancellationToken = default)
    {
        var normalizedCpf = CpfValidator.Normalize(cpf);

        if (normalizedCpf.Length == 0)
            return true;

        return !await dbContext.Customers
            .AnyAsync(x => x.Document == normalizedCpf, cancellationToken);
    }
}
