using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.Customer;

public sealed record CustomerTravelerDto(
    Guid Id,
    string FullName,
    TravelerType Type,
    bool IsPrimary,
    string? Document,
    DocumentType? DocumentType);
