using TravelAgency.Domain.Common;
using TravelAgency.Domain.Enums;

namespace TravelAgency.Domain.Entities;

public sealed class Reservation : BaseEntity
{
    private readonly List<Traveler> _travelers = [];
    private readonly List<ReservationItem> _items = [];
    private readonly List<Voucher> _vouchers = [];
    private readonly List<FinancialTransaction> _financialTransactions = [];
    private readonly List<Payment> _payments = [];
    private readonly List<UsefulContact> _usefulContacts = [];

    public string Code { get; private set; } = null!;
    public Guid CustomerId { get; private set; }
    public Customer Customer { get; private set; } = null!;
    public Guid TravelPackageId { get; private set; }
    public TravelPackage TravelPackage { get; private set; } = null!;
    public ReservationStatus Status { get; private set; } = ReservationStatus.Preparing;
    public PaymentStatus PaymentStatus { get; private set; } = PaymentStatus.Pending;
    public DateOnly TravelStartDate { get; private set; }
    public DateOnly TravelEndDate { get; private set; }
    public int TravelersCount { get; private set; }
    public decimal TotalAmount { get; private set; }
    public decimal DiscountAmount { get; private set; }
    public decimal NetAmount => TotalAmount - DiscountAmount;
    public string Currency { get; private set; } = "BRL";
    public DateTimeOffset ReservationDate { get; private set; } = DateTimeOffset.UtcNow;
    public ReservationSource Source { get; private set; } = ReservationSource.Admin;
    public Guid CreatedByUserId { get; private set; }
    public User CreatedByUser { get; private set; } = null!;
    public string? Notes { get; private set; }
    public string? CancellationReason { get; private set; }
    public DateTimeOffset? ConfirmedAt { get; private set; }
    public DateTimeOffset? CancelledAt { get; private set; }

    public IReadOnlyCollection<Traveler> Travelers => _travelers;
    public IReadOnlyCollection<ReservationItem> Items => _items;
    public IReadOnlyCollection<Voucher> Vouchers => _vouchers;
    public IReadOnlyCollection<FinancialTransaction> FinancialTransactions => _financialTransactions;
    public IReadOnlyCollection<Payment> Payments => _payments;
    public IReadOnlyCollection<UsefulContact> UsefulContacts => _usefulContacts;

    private Reservation()
    {
    }

    public static Reservation Create(
        Guid customerId,
        Guid travelPackageId,
        Guid createdByUserId,
        DateOnly travelStartDate,
        DateOnly travelEndDate,
        string currency = "BRL",
        ReservationSource source = ReservationSource.Admin,
        string? notes = null)
    {
        if (customerId == Guid.Empty)
            throw new DomainException("O cliente da reserva é obrigatório.");

        if (travelPackageId == Guid.Empty)
            throw new DomainException("O pacote da reserva é obrigatório.");

        if (createdByUserId == Guid.Empty)
            throw new DomainException("O usuário criador da reserva é obrigatório.");

        if (travelEndDate < travelStartDate)
            throw new DomainException("A data final da viagem não pode ser anterior à data inicial.");

        return new Reservation
        {
            Code = GenerateCode(),
            CustomerId = customerId,
            TravelPackageId = travelPackageId,
            CreatedByUserId = createdByUserId,
            TravelStartDate = travelStartDate,
            TravelEndDate = travelEndDate,
            Currency = currency.Trim().ToUpperInvariant(),
            Source = source,
            Notes = notes?.Trim()
        };
    }

    public void AddTraveler(Traveler traveler)
    {
        if (traveler.ReservationId != Id)
            throw new DomainException("O viajante não pertence a esta reserva.");

        _travelers.Add(traveler);
        TravelersCount = _travelers.Count;
        MarkAsUpdated();
    }

    public void AddItem(ReservationItem item)
    {
        if (item.ReservationId != Id)
            throw new DomainException("O item não pertence a esta reserva.");

        _items.Add(item);
        TotalAmount += item.TotalAmount;
        MarkAsUpdated();
    }

    public void AddVoucher(Voucher voucher)
    {
        if (voucher.ReservationId != Id)
            throw new DomainException("O voucher não pertence a esta reserva.");

        _vouchers.Add(voucher);
        MarkAsUpdated();
    }

    public void AddUsefulContact(UsefulContact contact)
    {
        if (contact.ReservationId != Id)
            throw new DomainException("O contato não pertence a esta reserva.");

        _usefulContacts.Add(contact);
        MarkAsUpdated();
    }

    public void RemoveUsefulContact(UsefulContact contact)
    {
        _usefulContacts.Remove(contact);
        MarkAsUpdated();
    }

    public void ApplyDiscount(decimal discount)
    {
        if (discount < 0)
            throw new DomainException("O desconto não pode ser negativo.");

        if (discount > TotalAmount)
            throw new DomainException("O desconto não pode ser maior que o valor total.");

        DiscountAmount = discount;
        MarkAsUpdated();
    }

    public void UpdatePaymentStatus(PaymentStatus status)
    {
        PaymentStatus = status;
        MarkAsUpdated();
    }

    public void UpdateNotes(string? notes)
    {
        Notes = notes?.Trim();
        MarkAsUpdated();
    }

    public void Confirm()
    {
        if (Status != ReservationStatus.Preparing)
            throw new DomainException("Somente reservas em preparação podem ser confirmadas.");

        Status = ReservationStatus.Confirmed;
        ConfirmedAt = DateTimeOffset.UtcNow;
        MarkAsUpdated();
    }

    public void Start()
    {
        if (Status != ReservationStatus.Confirmed)
            throw new DomainException("Somente reservas confirmadas podem ser iniciadas.");

        Status = ReservationStatus.InProgress;
        MarkAsUpdated();
    }

    public void Complete()
    {
        if (Status != ReservationStatus.InProgress)
            throw new DomainException("Somente reservas em andamento podem ser concluídas.");

        Status = ReservationStatus.Completed;
        MarkAsUpdated();
    }

    public void Cancel(string reason)
    {
        if (Status is ReservationStatus.Cancelled or ReservationStatus.Completed)
            throw new DomainException("A reserva não pode ser cancelada no status atual.");

        Status = ReservationStatus.Cancelled;
        CancellationReason = reason.Trim();
        CancelledAt = DateTimeOffset.UtcNow;
        MarkAsUpdated();
    }

    private static string GenerateCode()
        => $"RSV-{DateTimeOffset.UtcNow:yyMMdd}-{Random.Shared.Next(1000, 9999)}";
}
