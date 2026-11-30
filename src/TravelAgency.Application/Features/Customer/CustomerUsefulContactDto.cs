using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.Customer;

public sealed record CustomerUsefulContactDto(
    Guid Id,
    string Name,
    string? Role,
    string? Phone,
    string? Email,
    string? WhatsApp,
    string? Notes,
    ContactType Type,
    int SortOrder,
    bool IsVisibleToClient);