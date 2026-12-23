using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.TravelPackages;

public sealed record PublicPackageItemDto(
    Guid Id,
    ItemType Type,
    string Title,
    string? Description,
    DateTimeOffset? StartAt,
    DateTimeOffset? EndAt,
    string? Location,
    int SortOrder,
    decimal? Price,
    string? Currency,
    bool IsIncluded);
