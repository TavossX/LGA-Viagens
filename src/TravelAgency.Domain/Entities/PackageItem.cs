using TravelAgency.Domain.Common;
using TravelAgency.Domain.Enums;

namespace TravelAgency.Domain.Entities;

public sealed class PackageItem : BaseEntity
{
    private readonly List<ReservationItem> _reservationItems = [];

    public Guid TravelPackageId { get; private set; }
    public TravelPackage TravelPackage { get; private set; } = null!;
    public Guid? SupplierId { get; private set; }
    public Supplier? Supplier { get; private set; }
    public ItemType Type { get; private set; }
    public string Title { get; private set; } = null!;
    public string? Description { get; private set; }
    public DateTimeOffset? StartAt { get; private set; }
    public DateTimeOffset? EndAt { get; private set; }
    public string? Location { get; private set; }
    public string? ConfirmationCode { get; private set; }
    public string? Notes { get; private set; }
    public int SortOrder { get; private set; }
    public decimal? Price { get; private set; }
    public string? Currency { get; private set; }
    public bool IsIncluded { get; private set; } = true;
    public string? DetailsJson { get; private set; }
    public bool IsVisibleToClient { get; private set; }
    public string? VoucherStorageKey { get; private set; }
    public string? VoucherFileName { get; private set; }

    public IReadOnlyCollection<ReservationItem> ReservationItems => _reservationItems;

    private PackageItem()
    {
    }

    public static PackageItem Create(
        Guid travelPackageId,
        ItemType type,
        string title,
        int sortOrder,
        DateTimeOffset? startAt = null,
        DateTimeOffset? endAt = null,
        string? description = null,
        string? location = null,
        Guid? supplierId = null,
        string? confirmationCode = null,
        decimal? price = null,
        string? currency = null,
        bool isIncluded = true,
        string? detailsJson = null,
        bool isVisibleToClient = false,
        string? voucherStorageKey = null,
        string? voucherFileName = null)
    {
        if (travelPackageId == Guid.Empty)
            throw new DomainException("O pacote do item é obrigatório.");

        if (string.IsNullOrWhiteSpace(title))
            throw new DomainException("O título do item é obrigatório.");

        if (startAt is not null && endAt is not null && endAt < startAt)
            throw new DomainException("A data final do item não pode ser anterior à data inicial.");

        if (price is < 0)
            throw new DomainException("O preço do item não pode ser negativo.");

        return new PackageItem
        {
            TravelPackageId = travelPackageId,
            Type = type,
            Title = title.Trim(),
            Description = description?.Trim(),
            StartAt = startAt?.ToUniversalTime(),
            EndAt = endAt?.ToUniversalTime(),
            Location = location?.Trim(),
            SupplierId = supplierId,
            ConfirmationCode = confirmationCode?.Trim(),
            SortOrder = sortOrder,
            Price = price,
            Currency = currency?.Trim().ToUpperInvariant(),
            IsIncluded = isIncluded,
            DetailsJson = detailsJson,
            IsVisibleToClient = isVisibleToClient,
            VoucherStorageKey = voucherStorageKey?.Trim(),
            VoucherFileName = voucherFileName?.Trim()
        };
    }

    public void Update(
        ItemType type,
        string title,
        string? description,
        DateTimeOffset? startAt,
        DateTimeOffset? endAt,
        string? location,
        Guid? supplierId,
        string? confirmationCode,
        int sortOrder,
        decimal? price,
        string? currency,
        bool isIncluded,
        string? detailsJson,
        bool isVisibleToClient,
        string? voucherStorageKey,
        string? voucherFileName)
    {
        if (string.IsNullOrWhiteSpace(title))
            throw new DomainException("O título do item é obrigatório.");

        if (startAt is not null && endAt is not null && endAt < startAt)
            throw new DomainException("A data final do item não pode ser anterior à data inicial.");

        if (price is < 0)
            throw new DomainException("O preço do item não pode ser negativo.");

        Type = type;
        Title = title.Trim();
        Description = description?.Trim();
        StartAt = startAt?.ToUniversalTime();
        EndAt = endAt?.ToUniversalTime();
        Location = location?.Trim();
        SupplierId = supplierId;
        ConfirmationCode = confirmationCode?.Trim();
        SortOrder = sortOrder;
        Price = price;
        Currency = currency?.Trim().ToUpperInvariant();
        IsIncluded = isIncluded;
        DetailsJson = detailsJson;
        IsVisibleToClient = isVisibleToClient;
        VoucherStorageKey = voucherStorageKey?.Trim();
        VoucherFileName = voucherFileName?.Trim();
        MarkAsUpdated();
    }

    public void SetVisibility(bool isVisible)
    {
        IsVisibleToClient = isVisible;
        MarkAsUpdated();
    }

    public void AttachVoucher(string storageKey, string fileName)
    {
        if (string.IsNullOrWhiteSpace(storageKey))
            throw new DomainException("A chave de armazenamento do voucher é obrigatória.");

        if (string.IsNullOrWhiteSpace(fileName))
            throw new DomainException("O nome do arquivo do voucher é obrigatório.");

        VoucherStorageKey = storageKey.Trim();
        VoucherFileName = fileName.Trim();
        MarkAsUpdated();
    }

    public void RemoveVoucher()
    {
        VoucherStorageKey = null;
        VoucherFileName = null;
        MarkAsUpdated();
    }
}
