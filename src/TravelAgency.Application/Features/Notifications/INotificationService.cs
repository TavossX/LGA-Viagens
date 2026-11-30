using TravelAgency.Application.Common.Models;

namespace TravelAgency.Application.Features.Notifications;

public interface INotificationService
{
    Task<PagedResult<NotificationDto>> GetAllAsync(
        NotificationQuery query,
        CancellationToken cancellationToken = default);

    Task<NotificationDto?> GetByIdAsync(
        Guid id,
        CancellationToken cancellationToken = default);

    Task<Guid> CreateAsync(
        NotificationCreateDto dto,
        CancellationToken cancellationToken = default);

    Task MarkAsReadAsync(
        Guid id,
        CancellationToken cancellationToken = default);

    Task<int> MarkAllAsReadAsync(
        Guid customerId,
        CancellationToken cancellationToken = default);
}