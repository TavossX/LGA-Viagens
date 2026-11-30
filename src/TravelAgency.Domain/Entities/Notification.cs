using TravelAgency.Domain.Common;
using TravelAgency.Domain.Enums;

namespace TravelAgency.Domain.Entities;

public sealed class Notification : BaseEntity
{
    public Guid CustomerId { get; private set; }
    public Customer Customer { get; private set; } = null!;
    public Guid? ReservationId { get; private set; }
    public Reservation? Reservation { get; private set; }
    public Guid? ReservationItemId { get; private set; }
    public ReservationItem? ReservationItem { get; private set; }
    public NotificationType Type { get; private set; }
    public string Title { get; private set; } = null!;
    public string Message { get; private set; } = null!;
    public string? DataJson { get; private set; }
    public NotificationStatus Status { get; private set; } = NotificationStatus.Pending;
    public DateTimeOffset? SentAt { get; private set; }
    public DateTimeOffset? ReadAt { get; private set; }
    public string? ErrorMessage { get; private set; }

    private Notification()
    {
    }

    public static Notification Create(
        Guid customerId,
        NotificationType type,
        string title,
        string message,
        string? dataJson = null,
        Guid? reservationId = null,
        Guid? reservationItemId = null)
    {
        if (customerId == Guid.Empty)
            throw new DomainException("O cliente da notificação é obrigatório.");

        if (string.IsNullOrWhiteSpace(title))
            throw new DomainException("O título da notificação é obrigatório.");

        if (string.IsNullOrWhiteSpace(message))
            throw new DomainException("A mensagem da notificação é obrigatória.");

        return new Notification
        {
            CustomerId = customerId,
            ReservationId = reservationId,
            ReservationItemId = reservationItemId,
            Type = type,
            Title = title.Trim(),
            Message = message.Trim(),
            DataJson = dataJson,
            Status = NotificationStatus.Pending
        };
    }

    public void MarkAsSent()
    {
        Status = NotificationStatus.Sent;
        SentAt = DateTimeOffset.UtcNow;
        MarkAsUpdated();
    }

    public void MarkAsFailed(string errorMessage)
    {
        Status = NotificationStatus.Failed;
        ErrorMessage = errorMessage.Trim();
        MarkAsUpdated();
    }

    public void MarkAsRead()
    {
        if (Status == NotificationStatus.Sent)
        {
            Status = NotificationStatus.Read;
            ReadAt = DateTimeOffset.UtcNow;
            MarkAsUpdated();
        }
    }
}