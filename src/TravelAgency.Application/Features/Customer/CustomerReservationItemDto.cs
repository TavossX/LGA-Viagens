using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.Customer;

public sealed record CustomerReservationItemDto(
    Guid Id,
    ItemType Type,
    string Title,
    string? Description,
    DateTimeOffset? StartAt,
    DateTimeOffset? EndAt,
    string? Location,
    string? SupplierName,
    string? ConfirmationCode,
    string? Notes,
    string? DetailsJson,
    int SortOrder,
    string? Currency,
    decimal UnitPrice,
    int Quantity,
    decimal TotalAmount,
    bool IsVisibleToClient,
    string? VoucherStorageKey,
    string? VoucherFileName);
