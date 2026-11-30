using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.Customer;

public sealed record CustomerReservationSummaryDto(
    Guid Id,
    string Code,
    Guid TravelPackageId,
    string PackageTitle,
    string Destination,
    string Country,
    DateOnly TravelStartDate,
    DateOnly TravelEndDate,
    ReservationStatus Status,
    PaymentStatus PaymentStatus,
    decimal TotalAmount,
    decimal DiscountAmount,
    string Currency,
    int TravelersCount,
    int VoucherCount,
    string? CoverImageUrl,
    DateTimeOffset ReservationDate,
    DateTimeOffset? ConfirmedAt);
