using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.Customers;

public sealed record CustomerSummaryDto(
    Guid Id,
    string FullName,
    string? Email,
    string? Phone,
    string? Document,
    DocumentType? DocumentType,
    DateTimeOffset CreatedAt,
    int ReservationsCount,
    bool IsActive);
