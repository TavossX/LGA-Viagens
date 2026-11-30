using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.Notifications;

public interface INotificationCommandService
{
    Task<Guid> CreateAsync(
        NotificationCreateDto dto,
        CancellationToken cancellationToken = default);

    Task MarkAsSentAsync(
        Guid id,
        CancellationToken cancellationToken = default);

    Task MarkAsFailedAsync(
        Guid id,
        string errorMessage,
        CancellationToken cancellationToken = default);

    Task MarkAsReadAsync(
        Guid id,
        CancellationToken cancellationToken = default);

    Task<int> MarkAllAsReadAsync(
        Guid customerId,
        CancellationToken cancellationToken = default);

    Task SendPushNotificationAsync(
        Guid customerId,
        string title,
        string message,
        string? dataJson = null,
        NotificationType type = NotificationType.General,
        Guid? reservationId = null,
        Guid? reservationItemId = null,
        CancellationToken cancellationToken = default);
}