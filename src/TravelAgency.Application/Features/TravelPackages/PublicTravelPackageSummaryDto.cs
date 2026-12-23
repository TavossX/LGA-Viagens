namespace TravelAgency.Application.Features.TravelPackages;

public sealed record PublicTravelPackageSummaryDto(
    Guid Id,
    string Title,
    string Slug,
    string Destination,
    string Country,
    DateOnly StartDate,
    DateOnly EndDate,
    decimal BasePrice,
    string Currency,
    int Capacity,
    string? CoverImageUrl,
    int ItemsCount);
