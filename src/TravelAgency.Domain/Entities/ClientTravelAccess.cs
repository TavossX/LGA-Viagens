using TravelAgency.Domain.Common;
using TravelAgency.Domain.Enums;

namespace TravelAgency.Domain.Entities;

public sealed class ClientTravelAccess : BaseEntity
{
    public Guid CustomerId { get; private set; }
    public Guid TravelPackageId { get; private set; }
    public Guid? ReservationId { get; private set; }
    public ClientAccessStatus Status { get; private set; }
    public DateTimeOffset GrantedAt { get; private set; }
    public DateTimeOffset? RevokedAt { get; private set; }
    public DateTimeOffset? ExpiresAt { get; private set; }
    public Guid GrantedByUserId { get; private set; }

    public Customer? Customer { get; private set; }
    public TravelPackage? TravelPackage { get; private set; }
    public User? GrantedByUser { get; private set; }
    public Reservation? Reservation { get; private set; }

    private ClientTravelAccess() { }

    public static ClientTravelAccess Create(
        Guid customerId,
        Guid travelPackageId,
        Guid grantedByUserId,
        Guid? reservationId = null,
        DateTimeOffset? expiresAt = null)
    {
        return new ClientTravelAccess
        {
            CustomerId = customerId,
            TravelPackageId = travelPackageId,
            ReservationId = reservationId,
            Status = ClientAccessStatus.Active,
            GrantedAt = DateTimeOffset.UtcNow,
            ExpiresAt = expiresAt,
            GrantedByUserId = grantedByUserId
        };
    }

    public void Revoke()
    {
        if (Status == ClientAccessStatus.Revoked)
            return;

        Status = ClientAccessStatus.Revoked;
        RevokedAt = DateTimeOffset.UtcNow;
        ExpiresAt = DateTimeOffset.UtcNow;
    }

    public void Reactivate(DateTimeOffset? expiresAt)
    {
        Status = ClientAccessStatus.Active;
        RevokedAt = null;
        ExpiresAt = expiresAt;
        GrantedAt = DateTimeOffset.UtcNow;
        MarkAsUpdated();
    }

    public void Expire()
    {
        if (Status == ClientAccessStatus.Expired)
            return;

        Status = ClientAccessStatus.Expired;
        ExpiresAt = DateTimeOffset.UtcNow;
    }

    public bool IsAccessible(DateTimeOffset? at = null)
    {
        var now = at ?? DateTimeOffset.UtcNow;
        return Status == ClientAccessStatus.Active
            && (!ExpiresAt.HasValue || ExpiresAt.Value > now);
    }
}