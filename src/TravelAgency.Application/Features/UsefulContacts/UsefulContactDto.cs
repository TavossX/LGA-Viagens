using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.UsefulContacts;

public sealed record UsefulContactDto(
    Guid Id,
    Guid ReservationId,
    string Name,
    string? Role,
    string? Phone,
    string? Email,
    string? WhatsApp,
    string? Notes,
    ContactType Type,
    int SortOrder,
    bool IsVisibleToClient);

public sealed record UsefulContactCreateDto(
    Guid ReservationId,
    string Name,
    ContactType Type,
    string? Role,
    string? Phone,
    string? Email,
    string? WhatsApp,
    string? Notes,
    int SortOrder,
    bool IsVisibleToClient);

public sealed record UsefulContactUpdateDto(
    string Name,
    ContactType Type,
    string? Role,
    string? Phone,
    string? Email,
    string? WhatsApp,
    string? Notes,
    int SortOrder,
    bool IsVisibleToClient);