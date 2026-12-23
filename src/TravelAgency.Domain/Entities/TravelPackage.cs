using TravelAgency.Domain.Common;
using TravelAgency.Domain.Enums;

namespace TravelAgency.Domain.Entities;

public sealed class TravelPackage : BaseEntity
{
    private readonly List<PackageItem> _items = [];
    private readonly List<Reservation> _reservations = [];

    public string Code { get; private set; } = null!;
    public string Title { get; private set; } = null!;
    public string Slug { get; private set; } = null!;
    public string? Description { get; private set; }
    public string Destination { get; private set; } = null!;
    public string Country { get; private set; } = null!;
    public DateOnly StartDate { get; private set; }
    public DateOnly EndDate { get; private set; }
    public decimal BasePrice { get; private set; }
    public string Currency { get; private set; } = "BRL";
    public int Capacity { get; private set; }
    public PackageStatus Status { get; private set; } = PackageStatus.Draft;
    public string? CoverImageUrl { get; private set; }
    public string? MetadataJson { get; private set; }
    public DateTimeOffset? ClientAccessExpiresAt { get; private set; }

    public IReadOnlyCollection<PackageItem> Items => _items;
    public IReadOnlyCollection<Reservation> Reservations => _reservations;
    public IReadOnlyCollection<ClientTravelAccess> ClientTravelAccesses => _clientTravelAccesses;

    private readonly List<ClientTravelAccess> _clientTravelAccesses = [];

    private TravelPackage()
    {
    }

    public static TravelPackage Create(
        string code,
        string title,
        string slug,
        string destination,
        string country,
        DateOnly startDate,
        DateOnly endDate,
        decimal basePrice,
        int capacity,
        string? description = null,
        string currency = "BRL",
        string? coverImageUrl = null,
        string? metadataJson = null)
    {
        if (string.IsNullOrWhiteSpace(code))
            throw new DomainException("O código do pacote é obrigatório.");

        if (string.IsNullOrWhiteSpace(title))
            throw new DomainException("O título do pacote é obrigatório.");

        if (string.IsNullOrWhiteSpace(destination))
            throw new DomainException("O destino do pacote é obrigatório.");

        if (endDate < startDate)
            throw new DomainException("A data final do pacote não pode ser anterior à data inicial.");

        if (basePrice < 0)
            throw new DomainException("O preço base do pacote não pode ser negativo.");

        if (capacity <= 0)
            throw new DomainException("A capacidade do pacote deve ser maior que zero.");

        return new TravelPackage
        {
            Code = code.Trim().ToUpperInvariant(),
            Title = title.Trim(),
            Slug = slug.Trim().ToLowerInvariant(),
            Description = description?.Trim(),
            Destination = destination.Trim(),
            Country = country.Trim(),
            StartDate = startDate,
            EndDate = endDate,
            BasePrice = basePrice,
            Currency = currency.Trim().ToUpperInvariant(),
            Capacity = capacity,
            CoverImageUrl = coverImageUrl?.Trim(),
            MetadataJson = metadataJson
        };
    }

    public void Update(
        string title,
        string slug,
        string description,
        string destination,
        string country,
        DateOnly startDate,
        DateOnly endDate,
        decimal basePrice,
        int capacity,
        string currency,
        string? coverImageUrl,
        string? metadataJson)
    {
        if (string.IsNullOrWhiteSpace(title))
            throw new DomainException("O título do pacote é obrigatório.");

        if (endDate < startDate)
            throw new DomainException("A data final do pacote não pode ser anterior à data inicial.");

        if (basePrice < 0)
            throw new DomainException("O preço base do pacote não pode ser negativo.");

        if (capacity <= 0)
            throw new DomainException("A capacidade do pacote deve ser maior que zero.");

        Title = title.Trim();
        Slug = slug.Trim().ToLowerInvariant();
        Description = description?.Trim();
        Destination = destination.Trim();
        Country = country.Trim();
        StartDate = startDate;
        EndDate = endDate;
        BasePrice = basePrice;
        Capacity = capacity;
        Currency = currency.Trim().ToUpperInvariant();
        CoverImageUrl = coverImageUrl?.Trim();
        MetadataJson = metadataJson;
        MarkAsUpdated();
    }

    public void AddItem(PackageItem item)
    {
        if (item.TravelPackageId != Id)
            throw new DomainException("O item não pertence a este pacote.");

        _items.Add(item);
        MarkAsUpdated();
    }

    public void RemoveItem(PackageItem item)
    {
        _items.Remove(item);
        MarkAsUpdated();
    }

    public void ChangeStatus(PackageStatus status)
    {
        if (status == PackageStatus.Published && _items.Count == 0)
            throw new DomainException("Não é possível publicar um pacote sem itens.");

        Status = status;
        MarkAsUpdated();
    }

    public void Publish()
    {
        ChangeStatus(PackageStatus.Published);
    }

    public void MarkAsSoldOut()
    {
        Status = PackageStatus.SoldOut;
        MarkAsUpdated();
    }

    public void Archive()
    {
        Status = PackageStatus.Archived;
        MarkAsUpdated();
    }

    public void Cancel()
    {
        Status = PackageStatus.Cancelled;
        MarkAsUpdated();
    }

    public void SetClientAccessExpiresAt(DateTimeOffset? expiresAt)
    {
        ClientAccessExpiresAt = expiresAt;
        MarkAsUpdated();
    }
}
