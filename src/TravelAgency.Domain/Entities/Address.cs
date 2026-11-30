using TravelAgency.Domain.Common;

namespace TravelAgency.Domain.Entities;

public sealed class Address : BaseEntity
{
    public Guid? CustomerId { get; private set; }
    public Customer? Customer { get; private set; }
    public Guid? SupplierId { get; private set; }
    public Supplier? Supplier { get; private set; }
    public string Label { get; private set; } = null!;
    public string Street { get; private set; } = null!;
    public string Number { get; private set; } = null!;
    public string? Complement { get; private set; }
    public string District { get; private set; } = null!;
    public string City { get; private set; } = null!;
    public string State { get; private set; } = null!;
    public string PostalCode { get; private set; } = null!;
    public string Country { get; private set; } = "BR";
    public bool IsPrimary { get; private set; }

    private Address()
    {
    }

    public static Address ForCustomer(
        Guid customerId,
        string label,
        string street,
        string number,
        string district,
        string city,
        string state,
        string postalCode,
        string? complement = null,
        string country = "BR",
        bool isPrimary = false)
    {
        if (customerId == Guid.Empty)
            throw new DomainException("O cliente do endereço é obrigatório.");

        return Create(customerId, null, label, street, number, district, city, state, postalCode, complement, country, isPrimary);
    }

    public static Address ForSupplier(
        Guid supplierId,
        string label,
        string street,
        string number,
        string district,
        string city,
        string state,
        string postalCode,
        string? complement = null,
        string country = "BR",
        bool isPrimary = false)
    {
        if (supplierId == Guid.Empty)
            throw new DomainException("O fornecedor do endereço é obrigatório.");

        return Create(null, supplierId, label, street, number, district, city, state, postalCode, complement, country, isPrimary);
    }

    private static Address Create(
        Guid? customerId,
        Guid? supplierId,
        string label,
        string street,
        string number,
        string district,
        string city,
        string state,
        string postalCode,
        string? complement,
        string country,
        bool isPrimary)
    {
        if (string.IsNullOrWhiteSpace(street))
            throw new DomainException("O logradouro é obrigatório.");

        if (string.IsNullOrWhiteSpace(city))
            throw new DomainException("A cidade é obrigatória.");

        if (string.IsNullOrWhiteSpace(state))
            throw new DomainException("O estado é obrigatório.");

        return new Address
        {
            CustomerId = customerId,
            SupplierId = supplierId,
            Label = label.Trim(),
            Street = street.Trim(),
            Number = number.Trim(),
            Complement = complement?.Trim(),
            District = district.Trim(),
            City = city.Trim(),
            State = state.Trim().ToUpperInvariant(),
            PostalCode = postalCode.Trim(),
            Country = country.Trim().ToUpperInvariant(),
            IsPrimary = isPrimary
        };
    }

    public void Update(
        string label,
        string street,
        string number,
        string? complement,
        string district,
        string city,
        string state,
        string postalCode,
        string country,
        bool isPrimary)
    {
        if (string.IsNullOrWhiteSpace(street))
            throw new DomainException("O logradouro é obrigatório.");

        if (string.IsNullOrWhiteSpace(city))
            throw new DomainException("A cidade é obrigatória.");

        Label = label.Trim();
        Street = street.Trim();
        Number = number.Trim();
        Complement = complement?.Trim();
        District = district.Trim();
        City = city.Trim();
        State = state.Trim().ToUpperInvariant();
        PostalCode = postalCode.Trim();
        Country = country.Trim().ToUpperInvariant();
        IsPrimary = isPrimary;
        MarkAsUpdated();
    }

    public void MarkAsPrimary()
    {
        IsPrimary = true;
        MarkAsUpdated();
    }

    public void UnmarkAsPrimary()
    {
        IsPrimary = false;
        MarkAsUpdated();
    }
}
