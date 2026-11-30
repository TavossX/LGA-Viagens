using TravelAgency.Domain.Common;
using TravelAgency.Domain.Enums;

namespace TravelAgency.Domain.Entities;

public sealed class UsefulContact : BaseEntity
{
    public Guid ReservationId { get; private set; }
    public Reservation Reservation { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public string? Role { get; private set; }
    public string? Phone { get; private set; }
    public string? Email { get; private set; }
    public string? WhatsApp { get; private set; }
    public string? Notes { get; private set; }
    public ContactType Type { get; private set; }
    public int SortOrder { get; private set; }
    public bool IsVisibleToClient { get; private set; } = true;

    private UsefulContact()
    {
    }

    public static UsefulContact Create(
        Guid reservationId,
        string name,
        ContactType type,
        string? role = null,
        string? phone = null,
        string? email = null,
        string? whatsApp = null,
        string? notes = null,
        int sortOrder = 0,
        bool isVisibleToClient = true)
    {
        if (reservationId == Guid.Empty)
            throw new DomainException("A reserva do contato é obrigatória.");

        if (string.IsNullOrWhiteSpace(name))
            throw new DomainException("O nome do contato é obrigatório.");

        return new UsefulContact
        {
            ReservationId = reservationId,
            Name = name.Trim(),
            Role = role?.Trim(),
            Phone = phone?.Trim(),
            Email = email?.Trim().ToLowerInvariant(),
            WhatsApp = whatsApp?.Trim(),
            Notes = notes?.Trim(),
            Type = type,
            SortOrder = sortOrder,
            IsVisibleToClient = isVisibleToClient
        };
    }

    public void Update(
        string name,
        ContactType type,
        string? role,
        string? phone,
        string? email,
        string? whatsApp,
        string? notes,
        int sortOrder,
        bool isVisibleToClient)
    {
        if (string.IsNullOrWhiteSpace(name))
            throw new DomainException("O nome do contato é obrigatório.");

        Name = name.Trim();
        Type = type;
        Role = role?.Trim();
        Phone = phone?.Trim();
        Email = email?.Trim().ToLowerInvariant();
        WhatsApp = whatsApp?.Trim();
        Notes = notes?.Trim();
        SortOrder = sortOrder;
        IsVisibleToClient = isVisibleToClient;
        MarkAsUpdated();
    }

    public void SetVisibility(bool isVisible)
    {
        IsVisibleToClient = isVisible;
        MarkAsUpdated();
    }
}