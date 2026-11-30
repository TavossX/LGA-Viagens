using TravelAgency.Application.Common.Models;

namespace TravelAgency.Application.Features.TravelPackages;

public interface ITravelPackageService
{
    Task<PagedResult<TravelPackageSummaryDto>> GetPublishedAsync(
        TravelPackageQuery query,
        CancellationToken cancellationToken = default);

    Task<TravelPackageDetailsDto?> GetPublishedByIdAsync(
        Guid id,
        CancellationToken cancellationToken = default);

    Task<PagedResult<TravelPackageSummaryDto>> GetAllAsync(
        TravelPackageQuery query,
        CancellationToken cancellationToken = default);

    Task<TravelPackageDetailsDto?> GetByIdAsync(
        Guid id,
        CancellationToken cancellationToken = default);
}
