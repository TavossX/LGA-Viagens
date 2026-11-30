using Microsoft.EntityFrameworkCore;
using TravelAgency.Application.Common.Models;
using TravelAgency.Application.Features.Notifications;
using TravelAgency.Domain.Common;
using TravelAgency.Domain.Entities;
using TravelAgency.Domain.Enums;
using TravelAgency.Infrastructure.Persistence;

namespace TravelAgency.Infrastructure.Services;

public sealed class NotificationService(AppDbContext dbContext) : INotificationService
{
    private const int MaxPageSize = 100;

    public async Task<PagedResult<NotificationDto>> GetAllAsync(
        NotificationQuery query,
        CancellationToken cancellationToken = default)
    {
        var page = Math.Clamp(query.Page, 1, 100_000);
        var pageSize = Math.Clamp(query.PageSize, 1, MaxPageSize);

        IQueryable<Notification> notifications = dbContext.Notifications.AsNoTracking();

        if (query.CustomerId.HasValue)
        {
            notifications = notifications.Where(x => x.CustomerId == query.CustomerId.Value);
        }

        if (query.Type.HasValue)
        {
            notifications = notifications.Where(x => x.Type == query.Type.Value);
        }

        if (query.Status.HasValue)
        {
            notifications = notifications.Where(x => x.Status == query.Status.Value);
        }

        if (query.ReservationId.HasValue)
        {
            notifications = notifications.Where(x => x.ReservationId == query.ReservationId.Value);
        }

        var totalItems = await notifications.CountAsync(cancellationToken);

        var items = await notifications
            .OrderByDescending(x => x.CreatedAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Select(x => new NotificationDto(
                x.Id,
                x.CustomerId,
                x.ReservationId,
                x.ReservationItemId,
                x.Type,
                x.Title,
                x.Message,
                x.DataJson,
                x.Status,
                x.SentAt,
                x.ReadAt,
                x.ErrorMessage,
                x.CreatedAt))
            .ToListAsync(cancellationToken);

        return new PagedResult<NotificationDto>(items, page, pageSize, totalItems);
    }

    public async Task<NotificationDto?> GetByIdAsync(
        Guid id,
        CancellationToken cancellationToken = default)
    {
        var notification = await dbContext.Notifications
            .AsNoTracking()
            .FirstOrDefaultAsync(x => x.Id == id, cancellationToken);

        if (notification is null)
            return null;

        return new NotificationDto(
            notification.Id,
            notification.CustomerId,
            notification.ReservationId,
            notification.ReservationItemId,
            notification.Type,
            notification.Title,
            notification.Message,
            notification.DataJson,
            notification.Status,
            notification.SentAt,
            notification.ReadAt,
            notification.ErrorMessage,
            notification.CreatedAt);
    }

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
}