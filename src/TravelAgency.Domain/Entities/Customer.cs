using TravelAgency.Domain.Common;
using TravelAgency.Domain.Enums;

namespace TravelAgency.Domain.Entities;

public sealed class Customer : BaseEntity
{
    private readonly List<Address> _addresses = [];
    private readonly List<Reservation> _reservations = [];

    public string FullName { get; private set; } = null!;
    public string? Email { get; private set; }
    public string? Phone { get; private set; }
    public string? Document { get; private set; }
    public DocumentType? DocumentType { get; private set; }
    public DateOnly? BirthDate { get; private set; }
    public string? Notes { get; private set; }
    public bool IsActive { get; private set; } = true;

    public CustomerAccount? Account { get; private set; }
    public IReadOnlyCollection<Address> Addresses => _addresses;
    public IReadOnlyCollection<Reservation> Reservations => _reservations;
    public IReadOnlyCollection<ClientTravelAccess> ClientTravelAccesses => _clientTravelAccesses;

    private readonly List<ClientTravelAccess> _clientTravelAccesses = [];

    private Customer()
    {
    }

    public static Customer Create(
        string fullName,
        string? email = null,
        string? phone = null,
        string? document = null,
        DocumentType? documentType = null,
        DateOnly? birthDate = null,
        string? notes = null)
    {
        if (string.IsNullOrWhiteSpace(fullName))
            throw new DomainException("O nome do cliente é obrigatório.");

        return new Customer
        {
            FullName = fullName.Trim(),
            Email = email?.Trim().ToLowerInvariant(),
            Phone = phone?.Trim(),
            Document = document?.Trim(),
            DocumentType = documentType,
            BirthDate = birthDate,
            Notes = notes?.Trim()
        };
    }

    public void Update(
        string fullName,
        string? email,
        string? phone,
        string? document,
        DocumentType? documentType,
        DateOnly? birthDate,
        string? notes)
    {
        if (string.IsNullOrWhiteSpace(fullName))
            throw new DomainException("O nome do cliente é obrigatório.");

        FullName = fullName.Trim();
        Email = email?.Trim().ToLowerInvariant();
        Phone = phone?.Trim();
        Document = document?.Trim();
        DocumentType = documentType;
        BirthDate = birthDate;
        Notes = notes?.Trim();
        MarkAsUpdated();
    }

    public void AddAddress(Address address)
    {
        if (address.CustomerId != Id)
            throw new DomainException("O endereço não pertence a este cliente.");

        _addresses.Add(address);
        MarkAsUpdated();
    }

    public void Activate()
    {
        IsActive = true;
        MarkAsUpdated();
    }

    public void Deactivate()
    {
        IsActive = false;
        MarkAsUpdated();
    }

    public void Anonymize()
    {
        FullName = "Titular anonimizado";
        Email = null;
        Phone = null;
        Document = null;
        DocumentType = null;
        BirthDate = null;
        Notes = null;
        IsActive = false;
        MarkAsUpdated();
    }
}
