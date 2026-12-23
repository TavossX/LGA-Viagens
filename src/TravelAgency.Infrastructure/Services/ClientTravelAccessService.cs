using Microsoft.EntityFrameworkCore;
using TravelAgency.Application.Features.ClientAccess;
using TravelAgency.Domain.Common;
using TravelAgency.Domain.Entities;
using TravelAgency.Infrastructure.Persistence;

namespace TravelAgency.Infrastructure.Services;

public sealed class ClientTravelAccessService(AppDbContext dbContext) : IClientTravelAccessService
{
    public async Task<IReadOnlyCollection<ClientTravelAccessDto>> GetByPackageAsync(
        Guid packageId,
        CancellationToken cancellationToken = default)
    {
        var now = DateTimeOffset.UtcNow;

        var accesses = await dbContext.ClientTravelAccesses
            .AsNoTracking()
            .Where(x => x.TravelPackageId == packageId)
            .OrderBy(x => x.GrantedAt)
            .Select(x => new ClientTravelAccessDto(
                x.Id,
                x.CustomerId,
                x.Customer!.FullName,
                x.Customer.Email,
                x.TravelPackageId,
                x.TravelPackage!.Title,
                x.Status == Domain.Enums.ClientAccessStatus.Active
                    && x.ExpiresAt.HasValue
                    && x.ExpiresAt <= now
                    ? Domain.Enums.ClientAccessStatus.Expired
                    : x.Status,
                x.GrantedAt,
                x.ExpiresAt,
                x.Status == Domain.Enums.ClientAccessStatus.Active
                    && (!x.ExpiresAt.HasValue || x.ExpiresAt > now)))
            .ToListAsync(cancellationToken);

        return accesses;
    }

    public async Task<Guid> GrantAsync(
        Guid packageId,
        GrantClientAccessRequest request,
        Guid grantedByUserId,
        CancellationToken cancellationToken = default)
    {
        if (request.ExpiresAt.HasValue && request.ExpiresAt.Value <= DateTimeOffset.UtcNow)
            throw new DomainException("A data de expiração deve ser futura.");

        var packageExists = await dbContext.TravelPackages
            .AnyAsync(x => x.Id == packageId, cancellationToken);

        if (!packageExists)
            throw new DomainException("Pacote não encontrado.");

        var customerExists = await dbContext.Customers
            .AnyAsync(x => x.Id == request.CustomerId, cancellationToken);

        if (!customerExists)
            throw new DomainException("Cliente não encontrado.");

        var existing = await dbContext.ClientTravelAccesses
            .IgnoreQueryFilters()
            .FirstOrDefaultAsync(
                x => x.CustomerId == request.CustomerId && x.TravelPackageId == packageId,
                cancellationToken);

        if (existing is null)
        {
            var access = ClientTravelAccess.Create(
                request.CustomerId,
                packageId,
                grantedByUserId,
                expiresAt: request.ExpiresAt);

            dbContext.ClientTravelAccesses.Add(access);
            await dbContext.SaveChangesAsync(cancellationToken);

            return access.Id;
        }

        if (existing.IsDeleted)
            existing.Restore();

        existing.Reactivate(request.ExpiresAt);
        await dbContext.SaveChangesAsync(cancellationToken);

        return existing.Id;
    }

    public async Task RevokeAsync(
        Guid packageId,
        Guid accessId,
        CancellationToken cancellationToken = default)
    {
        var access = await dbContext.ClientTravelAccesses
            .FirstOrDefaultAsync(
                x => x.Id == accessId && x.TravelPackageId == packageId,
                cancellationToken);

        if (access is null)
            throw new DomainException("Acesso não encontrado.");

        access.Revoke();
        await dbContext.SaveChangesAsync(cancellationToken);
    }
}
