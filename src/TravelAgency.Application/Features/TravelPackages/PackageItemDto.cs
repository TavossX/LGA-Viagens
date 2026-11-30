using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.TravelPackages;

public sealed record PackageItemDto(
    Guid Id,
    ItemType Type,
    string Title,
    string? Description,
    DateTimeOffset? StartAt,
    DateTimeOffset? EndAt,
    string? Location,
    string? ConfirmationCode,
    int SortOrder,
    decimal? Price,
    string? Currency,
    bool IsIncluded,
    bool IsVisibleToClient,
    string? VoucherStorageKey,
    string? VoucherFileName);
