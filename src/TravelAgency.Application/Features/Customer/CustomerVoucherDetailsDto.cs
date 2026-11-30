using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.Customer;

public sealed record CustomerVoucherDetailsDto(
    Guid Id,
    Guid ReservationId,
    Guid? ReservationItemId,
    string ReservationCode,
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
    string? ItemTitle,
    string SnapshotJson,
    string Instructions);
