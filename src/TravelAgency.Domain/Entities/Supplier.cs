using TravelAgency.Domain.Common;
using TravelAgency.Domain.Enums;

namespace TravelAgency.Domain.Entities;

public sealed class Supplier : BaseEntity
{
    private readonly List<Address> _addresses = [];
    private readonly List<PackageItem> _packageItems = [];
    private readonly List<FinancialTransaction> _financialTransactions = [];

    public string LegalName { get; private set; } = null!;
    public string TradeName { get; private set; } = null!;
    public string? Document { get; private set; }
    public DocumentType? DocumentType { get; private set; }
    public SupplierType Type { get; private set; }
    public string? Email { get; private set; }
    public string? Phone { get; private set; }
    public string? ContactName { get; private set; }
    public string? Website { get; private set; }
    public string? Notes { get; private set; }
    public bool IsActive { get; private set; } = true;

    public IReadOnlyCollection<Address> Addresses => _addresses;
    public IReadOnlyCollection<PackageItem> PackageItems => _packageItems;
    public IReadOnlyCollection<FinancialTransaction> FinancialTransactions => _financialTransactions;

    private Supplier()
    {
    }

    public static Supplier Create(
        string legalName,
        string tradeName,
        SupplierType type,
        string? document = null,
        DocumentType? documentType = null,
        string? email = null,
        string? phone = null,
        string? contactName = null,
        string? website = null,
        string? notes = null)
    {
        if (string.IsNullOrWhiteSpace(legalName))
            throw new DomainException("A razão social do fornecedor é obrigatória.");

        if (string.IsNullOrWhiteSpace(tradeName))
            throw new DomainException("O nome fantasia do fornecedor é obrigatório.");

        return new Supplier
        {
            LegalName = legalName.Trim(),
            TradeName = tradeName.Trim(),
            Type = type,
            Document = document?.Trim(),
            DocumentType = documentType,
            Email = email?.Trim().ToLowerInvariant(),
            Phone = phone?.Trim(),
            ContactName = contactName?.Trim(),
            Website = website?.Trim(),
            Notes = notes?.Trim()
        };
    }

    public void Update(
        string legalName,
        string tradeName,
        SupplierType type,
        string? document,
        DocumentType? documentType,
        string? email,
        string? phone,
        string? contactName,
        string? website,
        string? notes)
    {
        if (string.IsNullOrWhiteSpace(legalName))
            throw new DomainException("A razão social do fornecedor é obrigatória.");

        if (string.IsNullOrWhiteSpace(tradeName))
            throw new DomainException("O nome fantasia do fornecedor é obrigatório.");

        LegalName = legalName.Trim();
        TradeName = tradeName.Trim();
        Type = type;
        Document = document?.Trim();
        DocumentType = documentType;
        Email = email?.Trim().ToLowerInvariant();
        Phone = phone?.Trim();
        ContactName = contactName?.Trim();
        Website = website?.Trim();
        Notes = notes?.Trim();
        MarkAsUpdated();
    }

    public void AddAddress(Address address)
    {
        if (address.SupplierId != Id)
            throw new DomainException("O endereço não pertence a este fornecedor.");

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
}
