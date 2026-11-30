using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.Customer;

public sealed record CustomerVoucherDto(
    Guid Id,
    Guid? ReservationItemId,
    string Code,
    VoucherType Type,
    VoucherStatus Status,
    string QrPayload,
    DateTimeOffset ValidFrom,
    DateTimeOffset ValidUntil,
    DateTimeOffset IssuedAt,
    DateTimeOffset? UsedAt,
    string? SupplierName,
    string? Location,
    string? ItemTitle);
