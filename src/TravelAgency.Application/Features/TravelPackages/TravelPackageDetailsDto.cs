using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.TravelPackages;

public sealed record TravelPackageDetailsDto(
    Guid Id,
    string Code,
    string Title,
    string Slug,
    string? Description,
    string Destination,
    string Country,
    DateOnly StartDate,
    DateOnly EndDate,
    decimal BasePrice,
    string Currency,
    int Capacity,
    PackageStatus Status,
    string? CoverImageUrl,
    IReadOnlyCollection<PackageItemDto> Items);
