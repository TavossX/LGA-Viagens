using TravelAgency.Domain.Common;
using TravelAgency.Domain.Enums;

namespace TravelAgency.Domain.Entities;

public sealed class ReservationItem : BaseEntity
{
    private readonly List<Voucher> _vouchers = [];

    public Guid ReservationId { get; private set; }
    public Reservation Reservation { get; private set; } = null!;
    public Guid? PackageItemId { get; private set; }
    public PackageItem? PackageItem { get; private set; }
    public ItemType Type { get; private set; }
    public string Title { get; private set; } = null!;
    public string? Description { get; private set; }
    public DateTimeOffset? StartAt { get; private set; }
    public DateTimeOffset? EndAt { get; private set; }
    public string? Location { get; private set; }
    public string? SupplierName { get; private set; }
    public string? ConfirmationCode { get; private set; }
    public string? Notes { get; private set; }
    public decimal UnitPrice { get; private set; }
    public int Quantity { get; private set; }
    public decimal TotalAmount { get; private set; }
    public string Currency { get; private set; } = "BRL";
    public string? DetailsJson { get; private set; }
    public int SortOrder { get; private set; }
    public bool IsVisibleToClient { get; private set; }
    public string? VoucherStorageKey { get; private set; }
    public string? VoucherFileName { get; private set; }

    public IReadOnlyCollection<Voucher> Vouchers => _vouchers;

    private ReservationItem()
    {
    }

    public static ReservationItem CreateFromPackageItem(
        Guid reservationId,
        PackageItem packageItem,
        int quantity = 1)
    {
        if (reservationId == Guid.Empty)
            throw new DomainException("A reserva do item é obrigatória.");

        if (packageItem is null)
            throw new DomainException("O item do pacote é obrigatório.");

        if (quantity <= 0)
            throw new DomainException("A quantidade do item deve ser maior que zero.");

        var unitPrice = packageItem.Price ?? 0m;
        var currency = packageItem.Currency ?? "BRL";

        return new ReservationItem
        {
            ReservationId = reservationId,
            PackageItemId = packageItem.Id,
            Type = packageItem.Type,
            Title = packageItem.Title,
            Description = packageItem.Description,
            StartAt = packageItem.StartAt,
            EndAt = packageItem.EndAt,
            Location = packageItem.Location,
            SupplierName = packageItem.Supplier?.TradeName,
            ConfirmationCode = packageItem.ConfirmationCode,
            UnitPrice = unitPrice,
            Quantity = quantity,
            TotalAmount = unitPrice * quantity,
            Currency = currency,
            DetailsJson = packageItem.DetailsJson,
            SortOrder = packageItem.SortOrder,
            IsVisibleToClient = false
        };
    }

    public void UpdatePrice(decimal unitPrice, int quantity)
    {
        if (unitPrice < 0)
            throw new DomainException("O valor unitário não pode ser negativo.");

        if (quantity <= 0)
            throw new DomainException("A quantidade do item deve ser maior que zero.");

        UnitPrice = unitPrice;
        Quantity = quantity;
        TotalAmount = unitPrice * quantity;
        MarkAsUpdated();
    }

    public void SetVisibility(bool isVisible)
    {
        IsVisibleToClient = isVisible;
        MarkAsUpdated();
    }

    public void UpdateConfirmationCode(string? confirmationCode)
    {
        ConfirmationCode = confirmationCode?.Trim();
        MarkAsUpdated();
    }

    public void UpdateNotes(string? notes)
    {
        Notes = notes?.Trim();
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
