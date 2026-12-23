namespace TravelAgency.Application.Features.TravelPackages;

public sealed record PublicTravelPackageDetailsDto(
    Guid Id,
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
    string? CoverImageUrl,
    IReadOnlyCollection<PublicPackageItemDto> Items);
