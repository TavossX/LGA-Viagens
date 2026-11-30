using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.Notifications;

public sealed record NotificationDto(
    Guid Id,
    Guid CustomerId,
    Guid? ReservationId,
    Guid? ReservationItemId,
    NotificationType Type,
    string Title,
    string Message,
    string? DataJson,
    NotificationStatus Status,
    DateTimeOffset? SentAt,
    DateTimeOffset? ReadAt,
    string? ErrorMessage,
    DateTimeOffset CreatedAt);

public sealed record NotificationCreateDto(
    Guid CustomerId,
    NotificationType Type,
    string Title,
    string Message,
    string? DataJson,
    Guid? ReservationId,
    Guid? ReservationItemId);

public sealed record NotificationQuery(
    Guid? CustomerId,
    NotificationType? Type,
    NotificationStatus? Status,
    Guid? ReservationId,
    int Page = 1,
    int PageSize = 20);