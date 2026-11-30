using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.Customer;

public sealed record CustomerReservationDetailsDto(
    Guid Id,
    string Code,
    Guid TravelPackageId,
    string PackageTitle,
    string? PackageDescription,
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
    string? Notes,
    string? CancellationReason,
    DateTimeOffset ReservationDate,
    DateTimeOffset? ConfirmedAt,
    DateTimeOffset? CancelledAt,
    string? CoverImageUrl,
    IReadOnlyCollection<CustomerTravelerDto> Travelers,
    IReadOnlyCollection<CustomerReservationItemDto> Items,
    IReadOnlyCollection<CustomerVoucherDto> Vouchers,
    IReadOnlyCollection<CustomerUsefulContactDto> UsefulContacts);
