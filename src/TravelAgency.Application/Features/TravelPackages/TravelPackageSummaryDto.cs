using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.TravelPackages;

public sealed record TravelPackageSummaryDto(
    Guid Id,
    string Code,
    string Title,
    string Slug,
    string Destination,
    string Country,
    DateOnly StartDate,
    DateOnly EndDate,
    decimal BasePrice,
    string Currency,
    int Capacity,
    PackageStatus Status,
    string? CoverImageUrl,
    int ItemsCount);
