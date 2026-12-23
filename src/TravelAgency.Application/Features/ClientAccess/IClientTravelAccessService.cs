namespace TravelAgency.Application.Features.ClientAccess;

public interface IClientTravelAccessService
{
    Task<IReadOnlyCollection<ClientTravelAccessDto>> GetByPackageAsync(
        Guid packageId,
        CancellationToken cancellationToken = default);

    Task<Guid> GrantAsync(
        Guid packageId,
        GrantClientAccessRequest request,
        Guid grantedByUserId,
        CancellationToken cancellationToken = default);

    Task RevokeAsync(
        Guid packageId,
        Guid accessId,
        CancellationToken cancellationToken = default);
}
