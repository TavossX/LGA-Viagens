using TravelAgency.Domain.Common;

namespace TravelAgency.Domain.Entities;

public sealed class CustomerAccount : BaseEntity
{
    private readonly List<RefreshToken> _refreshTokens = [];
    private readonly List<AuditLog> _auditLogs = [];

    public Guid CustomerId { get; private set; }
    public Customer Customer { get; private set; } = null!;
    public string Email { get; private set; } = null!;
    public string PasswordHash { get; private set; } = null!;
    public string? Phone { get; private set; }
    public bool IsActive { get; private set; } = true;
    public DateTimeOffset? LastLoginAt { get; private set; }

    public IReadOnlyCollection<RefreshToken> RefreshTokens => _refreshTokens;
    public IReadOnlyCollection<AuditLog> AuditLogs => _auditLogs;

    private CustomerAccount()
    {
    }

    public static CustomerAccount Create(Guid customerId, string email, string passwordHash, string? phone = null)
    {
        if (customerId == Guid.Empty)
            throw new DomainException("O cliente da conta é obrigatório.");

        if (string.IsNullOrWhiteSpace(email))
            throw new DomainException("O e-mail da conta é obrigatório.");

        if (string.IsNullOrWhiteSpace(passwordHash))
            throw new DomainException("O hash de senha é obrigatório.");

        return new CustomerAccount
        {
            CustomerId = customerId,
            Email = email.Trim().ToLowerInvariant(),
            PasswordHash = passwordHash,
            Phone = phone?.Trim()
        };
    }

    public void UpdateContact(string email, string? phone)
    {
        if (string.IsNullOrWhiteSpace(email))
            throw new DomainException("O e-mail da conta é obrigatório.");

        Email = email.Trim().ToLowerInvariant();
        Phone = phone?.Trim();
        MarkAsUpdated();
    }

    public void ChangePasswordHash(string passwordHash)
    {
        if (string.IsNullOrWhiteSpace(passwordHash))
            throw new DomainException("O hash de senha é obrigatório.");

        PasswordHash = passwordHash;
        MarkAsUpdated();
    }

    public void RegisterLogin()
    {
        LastLoginAt = DateTimeOffset.UtcNow;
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
        Email = $"anonimizado+{Id}@exemplo.invalid";
        Phone = null;
        PasswordHash = "removido";
        LastLoginAt = null;
        IsActive = false;

        foreach (var token in _refreshTokens.Where(x => x.RevokedAt is null))
        {
            token.Revoke();
        }

        MarkAsUpdated();
    }
}
