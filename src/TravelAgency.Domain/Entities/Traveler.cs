using TravelAgency.Domain.Common;
using TravelAgency.Domain.Enums;

namespace TravelAgency.Domain.Entities;

public sealed class Traveler : BaseEntity
{
    public Guid ReservationId { get; private set; }
    public Reservation Reservation { get; private set; } = null!;
    public string FullName { get; private set; } = null!;
    public string? Document { get; private set; }
    public DocumentType? DocumentType { get; private set; }
    public DateOnly? BirthDate { get; private set; }
    public TravelerType Type { get; private set; }
    public string? Email { get; private set; }
    public string? Phone { get; private set; }
    public string? SpecialNeeds { get; private set; }
    public bool IsPrimary { get; private set; }

    private Traveler()
    {
    }

    public static Traveler Create(
        Guid reservationId,
        string fullName,
        TravelerType type,
        string? document = null,
        DocumentType? documentType = null,
        DateOnly? birthDate = null,
        string? email = null,
        string? phone = null,
        string? specialNeeds = null,
        bool isPrimary = false)
    {
        if (reservationId == Guid.Empty)
            throw new DomainException("A reserva do viajante é obrigatória.");

        if (string.IsNullOrWhiteSpace(fullName))
            throw new DomainException("O nome do viajante é obrigatório.");

        return new Traveler
        {
            ReservationId = reservationId,
            FullName = fullName.Trim(),
            Type = type,
            Document = document?.Trim(),
            DocumentType = documentType,
            BirthDate = birthDate,
            Email = email?.Trim().ToLowerInvariant(),
            Phone = phone?.Trim(),
            SpecialNeeds = specialNeeds?.Trim(),
            IsPrimary = isPrimary
        };
    }

    public void Update(
        string fullName,
        TravelerType type,
        string? document,
        DocumentType? documentType,
        DateOnly? birthDate,
        string? email,
        string? phone,
        string? specialNeeds,
        bool isPrimary)
    {
        if (string.IsNullOrWhiteSpace(fullName))
            throw new DomainException("O nome do viajante é obrigatório.");

        FullName = fullName.Trim();
        Type = type;
        Document = document?.Trim();
        DocumentType = documentType;
        BirthDate = birthDate;
        Email = email?.Trim().ToLowerInvariant();
        Phone = phone?.Trim();
        SpecialNeeds = specialNeeds?.Trim();
        IsPrimary = isPrimary;
        MarkAsUpdated();
    }
}
