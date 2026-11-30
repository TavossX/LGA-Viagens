using TravelAgency.Domain.Common;
using TravelAgency.Domain.Enums;

namespace TravelAgency.Domain.Entities;

public sealed class Voucher : BaseEntity
{
    public Guid ReservationId { get; private set; }
    public Reservation Reservation { get; private set; } = null!;
    public Guid? ReservationItemId { get; private set; }
    public ReservationItem? ReservationItem { get; private set; }
    public string Code { get; private set; } = null!;
    public VoucherType Type { get; private set; }
    public VoucherStatus Status { get; private set; } = VoucherStatus.Active;
    public string QrPayload { get; private set; } = null!;
    public DateTimeOffset ValidFrom { get; private set; }
    public DateTimeOffset ValidUntil { get; private set; }
    public DateTimeOffset IssuedAt { get; private set; } = DateTimeOffset.UtcNow;
    public DateTimeOffset? UsedAt { get; private set; }
    public string SnapshotJson { get; private set; } = "{}";
    public string? PdfStorageKey { get; private set; }
    public int Version { get; private set; } = 1;

    private Voucher()
    {
    }

    public static Voucher Issue(
        Guid reservationId,
        VoucherType type,
        string code,
        string qrPayload,
        DateTimeOffset validFrom,
        DateTimeOffset validUntil,
        string snapshotJson,
        Guid? reservationItemId = null)
    {
        if (reservationId == Guid.Empty)
            throw new DomainException("A reserva do voucher é obrigatória.");

        if (string.IsNullOrWhiteSpace(code))
            throw new DomainException("O código do voucher é obrigatório.");

        if (string.IsNullOrWhiteSpace(qrPayload))
            throw new DomainException("O payload do QR Code é obrigatório.");

        if (validUntil < validFrom)
            throw new DomainException("A validade final do voucher não pode ser anterior à inicial.");

        return new Voucher
        {
            ReservationId = reservationId,
            ReservationItemId = reservationItemId,
            Type = type,
            Code = code.Trim().ToUpperInvariant(),
            QrPayload = qrPayload,
            ValidFrom = validFrom,
            ValidUntil = validUntil,
            SnapshotJson = string.IsNullOrWhiteSpace(snapshotJson) ? "{}" : snapshotJson
        };
    }

    public void MarkAsUsed()
    {
        if (Status != VoucherStatus.Active)
            throw new DomainException("Somente vouchers ativos podem ser utilizados.");

        Status = VoucherStatus.Used;
        UsedAt = DateTimeOffset.UtcNow;
        MarkAsUpdated();
    }

    public void Cancel()
    {
        if (Status == VoucherStatus.Used)
            throw new DomainException("Um voucher já utilizado não pode ser cancelado.");

        Status = VoucherStatus.Cancelled;
        MarkAsUpdated();
    }

    public void Expire()
    {
        if (Status != VoucherStatus.Active)
            return;

        Status = VoucherStatus.Expired;
        MarkAsUpdated();
    }

    public void Reissue(string qrPayload, DateTimeOffset validFrom, DateTimeOffset validUntil, string snapshotJson)
    {
        if (Status == VoucherStatus.Used)
            throw new DomainException("Um voucher já utilizado não pode ser reemitido.");

        if (string.IsNullOrWhiteSpace(qrPayload))
            throw new DomainException("O payload do QR Code é obrigatório.");

        if (validUntil < validFrom)
            throw new DomainException("A validade final do voucher não pode ser anterior à inicial.");

        QrPayload = qrPayload;
        ValidFrom = validFrom;
        ValidUntil = validUntil;
        SnapshotJson = string.IsNullOrWhiteSpace(snapshotJson) ? "{}" : snapshotJson;
        Status = VoucherStatus.Active;
        UsedAt = null;
        Version++;
        MarkAsUpdated();
    }

    public void AttachPdf(string storageKey)
    {
        if (string.IsNullOrWhiteSpace(storageKey))
            throw new DomainException("A chave de armazenamento do PDF é obrigatória.");

        PdfStorageKey = storageKey.Trim();
        MarkAsUpdated();
    }
}
