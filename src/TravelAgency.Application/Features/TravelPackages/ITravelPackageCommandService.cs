using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.TravelPackages;

public interface ITravelPackageCommandService
{
    Task<Guid> CreateAsync(
        TravelPackageCreateDto dto,
        CancellationToken cancellationToken = default);

    Task UpdateAsync(
        Guid id,
        TravelPackageCreateDto dto,
        CancellationToken cancellationToken = default);

    Task DeleteAsync(
        Guid id,
        CancellationToken cancellationToken = default);

    Task ChangeStatusAsync(
        Guid id,
        PackageStatus status,
        CancellationToken cancellationToken = default);

    Task<Guid> DuplicateAsync(
        Guid id,
        string newCode,
        string newTitle,
        DateOnly newStartDate,
        DateOnly newEndDate,
        CancellationToken cancellationToken = default);
}
