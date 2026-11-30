using TravelAgency.Domain.Common;
using TravelAgency.Domain.Enums;

namespace TravelAgency.Domain.Entities;

public sealed class FinancialTransaction : BaseEntity
{
    private readonly List<Payment> _payments = [];

    public Guid? ReservationId { get; private set; }
    public Reservation? Reservation { get; private set; }
    public Guid? SupplierId { get; private set; }
    public Supplier? Supplier { get; private set; }
    public FinancialTransactionType Type { get; private set; }
    public string Category { get; private set; } = null!;
    public string Description { get; private set; } = null!;
    public decimal Amount { get; private set; }
    public string Currency { get; private set; } = "BRL";
    public DateOnly DueDate { get; private set; }
    public DateTimeOffset? PaidAt { get; private set; }
    public FinancialTransactionStatus Status { get; private set; } = FinancialTransactionStatus.Pending;
    public PaymentMethod? PaymentMethod { get; private set; }
    public int? InstallmentNumber { get; private set; }
    public int? TotalInstallments { get; private set; }
    public string? ExternalReference { get; private set; }
    public string? MetadataJson { get; private set; }

    public IReadOnlyCollection<Payment> Payments => _payments;

    private FinancialTransaction()
    {
    }

    public static FinancialTransaction Create(
        FinancialTransactionType type,
        string category,
        string description,
        decimal amount,
        string currency,
        DateOnly dueDate,
        Guid? reservationId = null,
        Guid? supplierId = null,
        PaymentMethod? paymentMethod = null,
        int? installmentNumber = null,
        int? totalInstallments = null,
        string? externalReference = null,
        string? metadataJson = null)
    {
        if (string.IsNullOrWhiteSpace(category))
            throw new DomainException("A categoria do lançamento é obrigatória.");

        if (string.IsNullOrWhiteSpace(description))
            throw new DomainException("A descrição do lançamento é obrigatória.");

        if (amount <= 0)
            throw new DomainException("O valor do lançamento deve ser maior que zero.");

        if (installmentNumber is not null && totalInstallments is not null && installmentNumber > totalInstallments)
            throw new DomainException("A parcela não pode ser maior que o total de parcelas.");

        return new FinancialTransaction
        {
            ReservationId = reservationId,
            SupplierId = supplierId,
            Type = type,
            Category = category.Trim(),
            Description = description.Trim(),
            Amount = amount,
            Currency = currency.Trim().ToUpperInvariant(),
            DueDate = dueDate,
            PaymentMethod = paymentMethod,
            InstallmentNumber = installmentNumber,
            TotalInstallments = totalInstallments,
            ExternalReference = externalReference?.Trim(),
            MetadataJson = metadataJson
        };
    }

    public void MarkAsPaid(DateTimeOffset paidAt)
    {
        if (Status == FinancialTransactionStatus.Cancelled)
            throw new DomainException("Um lançamento cancelado não pode ser pago.");

        Status = FinancialTransactionStatus.Paid;
        PaidAt = paidAt;
        MarkAsUpdated();
    }

    public void Cancel()
    {
        if (Status == FinancialTransactionStatus.Paid)
            throw new DomainException("Um lançamento pago não pode ser cancelado.");

        Status = FinancialTransactionStatus.Cancelled;
        MarkAsUpdated();
    }

    public void MarkAsOverdue()
    {
        if (Status != FinancialTransactionStatus.Pending)
            return;

        if (DueDate >= DateOnly.FromDateTime(DateTime.UtcNow))
            return;

        Status = FinancialTransactionStatus.Overdue;
        MarkAsUpdated();
    }
}
