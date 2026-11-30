using Microsoft.EntityFrameworkCore;
using TravelAgency.Application.Features.Notifications;
using TravelAgency.Domain.Common;
using TravelAgency.Domain.Entities;
using TravelAgency.Domain.Enums;
using TravelAgency.Infrastructure.Persistence;

namespace TravelAgency.Infrastructure.Services;

public sealed class NotificationCommandService(AppDbContext dbContext) : INotificationCommandService
{
    public async Task<Guid> CreateAsync(
        NotificationCreateDto dto,
        CancellationToken cancellationToken = default)
    {
        var notification = Notification.Create(
            dto.CustomerId,
            dto.Type,
            dto.Title,
            dto.Message,
            dto.DataJson,
            dto.ReservationId,
            dto.ReservationItemId);

        dbContext.Notifications.Add(notification);
        await dbContext.SaveChangesAsync(cancellationToken);

        return notification.Id;
    }

    public async Task MarkAsSentAsync(
        Guid id,
        CancellationToken cancellationToken = default)
    {
        var notification = await dbContext.Notifications
            .FirstOrDefaultAsync(x => x.Id == id && !x.IsDeleted, cancellationToken);

        if (notification is null)
            throw new DomainException("Notificação não encontrada.");

        notification.MarkAsSent();
        await dbContext.SaveChangesAsync(cancellationToken);
    }

    public async Task MarkAsFailedAsync(
        Guid id,
        string errorMessage,
        CancellationToken cancellationToken = default)
    {
        var notification = await dbContext.Notifications
            .FirstOrDefaultAsync(x => x.Id == id && !x.IsDeleted, cancellationToken);

        if (notification is null)
            throw new DomainException("Notificação não encontrada.");

        notification.MarkAsFailed(errorMessage);
        await dbContext.SaveChangesAsync(cancellationToken);
    }

    public async Task MarkAsReadAsync(
        Guid id,
        CancellationToken cancellationToken = default)
    {
        var notification = await dbContext.Notifications
            .FirstOrDefaultAsync(x => x.Id == id && !x.IsDeleted, cancellationToken);

        if (notification is null)
            throw new DomainException("Notificação não encontrada.");

        notification.MarkAsRead();
        await dbContext.SaveChangesAsync(cancellationToken);
    }

    public async Task<int> MarkAllAsReadAsync(
        Guid customerId,
        CancellationToken cancellationToken = default)
    {
        var notifications = await dbContext.Notifications
            .Where(x => x.CustomerId == customerId && x.Status == NotificationStatus.Sent && !x.IsDeleted)
            .ToListAsync(cancellationToken);

        foreach (var notification in notifications)
        {
            notification.MarkAsRead();
        }

        await dbContext.SaveChangesAsync(cancellationToken);

        return notifications.Count;
    }

    public async Task SendPushNotificationAsync(
        Guid customerId,
        string title,
        string message,
        string? dataJson = null,
        NotificationType type = NotificationType.General,
        Guid? reservationId = null,
        Guid? reservationItemId = null,
        CancellationToken cancellationToken = default)
    {
        var notification = Notification.Create(
            customerId,
            type,
            title,
            message,
            dataJson,
            reservationId,
            reservationItemId);

        dbContext.Notifications.Add(notification);

        try
        {
            await dbContext.SaveChangesAsync(cancellationToken);
            notification.MarkAsSent();
            await dbContext.SaveChangesAsync(cancellationToken);
        }
        catch (Exception ex)
        {
            notification.MarkAsFailed(ex.Message);
            await dbContext.SaveChangesAsync(cancellationToken);
            throw;
        }
    }
}