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

    Task<PagedResult<PublicTravelPackageSummaryDto>> GetPublishedPublicAsync(
        TravelPackageQuery query,
        CancellationToken cancellationToken = default);

    Task<PublicTravelPackageDetailsDto?> GetPublishedPublicByIdAsync(
        Guid id,
        CancellationToken cancellationToken = default);

    Task<PublicTravelPackageDetailsDto?> GetPublishedPublicBySlugAsync(
        string slug,
        CancellationToken cancellationToken = default);

    Task<PagedResult<TravelPackageSummaryDto>> GetAllAsync(
        TravelPackageQuery query,
        CancellationToken cancellationToken = default);

    Task<TravelPackageDetailsDto?> GetByIdAsync(
        Guid id,
        CancellationToken cancellationToken = default);

    Task<TravelPackageFullDto?> GetPublishedFullAsync(
        Guid id,
        Guid customerId,
        CancellationToken cancellationToken = default);

    Task<SyncStatusDto?> GetSyncStatusAsync(
        Guid id,
        Guid customerId,
        string? clientEtag = null,
        CancellationToken cancellationToken = default);

    Task<DownloadUrlsDto?> GetDownloadUrlsAsync(
        Guid id,
        Guid customerId,
        CancellationToken cancellationToken = default);
}
