using TravelAgency.Domain.Common;
using TravelAgency.Domain.Enums;

namespace TravelAgency.Domain.Entities;

public sealed class Payment : BaseEntity
{
    public Guid ReservationId { get; private set; }
    public Reservation Reservation { get; private set; } = null!;
    public Guid? FinancialTransactionId { get; private set; }
    public FinancialTransaction? FinancialTransaction { get; private set; }
    public string? Provider { get; private set; }
    public string? ProviderPaymentId { get; private set; }
    public PaymentMethod Method { get; private set; }
    public decimal Amount { get; private set; }
    public string Currency { get; private set; } = "BRL";
    public int Installments { get; private set; } = 1;
    public PaymentRecordStatus Status { get; private set; } = PaymentRecordStatus.Pending;
    public DateTimeOffset? PaidAt { get; private set; }
    public string? RawResponseJson { get; private set; }

    private Payment()
    {
    }

    public static Payment Create(
        Guid reservationId,
        PaymentMethod method,
        decimal amount,
        string currency,
        Guid? financialTransactionId = null,
        string? provider = null,
        string? providerPaymentId = null,
        int installments = 1,
        string? rawResponseJson = null)
    {
        if (reservationId == Guid.Empty)
            throw new DomainException("A reserva do pagamento é obrigatória.");

        if (amount <= 0)
            throw new DomainException("O valor do pagamento deve ser maior que zero.");

        if (installments <= 0)
            throw new DomainException("O número de parcelas deve ser maior que zero.");

        return new Payment
        {
            ReservationId = reservationId,
            FinancialTransactionId = financialTransactionId,
            Method = method,
            Amount = amount,
            Currency = currency.Trim().ToUpperInvariant(),
            Installments = installments,
            Provider = provider?.Trim(),
            ProviderPaymentId = providerPaymentId?.Trim(),
            RawResponseJson = rawResponseJson
        };
    }

    public void MarkAsAuthorized()
    {
        Status = PaymentRecordStatus.Authorized;
        MarkAsUpdated();
    }

    public void MarkAsPaid(DateTimeOffset paidAt)
    {
        if (Status == PaymentRecordStatus.Refunded)
            throw new DomainException("Um pagamento estornado não pode ser pago novamente.");

        Status = PaymentRecordStatus.Paid;
        PaidAt = paidAt;
        MarkAsUpdated();
    }

    public void MarkAsFailed(string? rawResponseJson = null)
    {
        Status = PaymentRecordStatus.Failed;
        RawResponseJson = rawResponseJson ?? RawResponseJson;
        MarkAsUpdated();
    }

    public void Refund(string? rawResponseJson = null)
    {
        if (Status != PaymentRecordStatus.Paid)
            throw new DomainException("Somente pagamentos pagos podem ser estornados.");

        Status = PaymentRecordStatus.Refunded;
        RawResponseJson = rawResponseJson ?? RawResponseJson;
        MarkAsUpdated();
    }
}
