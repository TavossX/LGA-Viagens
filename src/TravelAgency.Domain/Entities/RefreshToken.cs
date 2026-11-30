using TravelAgency.Domain.Common;

namespace TravelAgency.Domain.Entities;

public sealed class RefreshToken : BaseEntity
{
    public Guid? UserId { get; private set; }
    public User? User { get; private set; }
    public Guid? CustomerAccountId { get; private set; }
    public CustomerAccount? CustomerAccount { get; private set; }
    public string TokenHash { get; private set; } = null!;
    public DateTimeOffset ExpiresAt { get; private set; }
    public DateTimeOffset? RevokedAt { get; private set; }

    public bool IsActive => RevokedAt is null && ExpiresAt > DateTimeOffset.UtcNow;

    private RefreshToken()
    {
    }

    public static RefreshToken Create(
        string tokenHash,
        DateTimeOffset expiresAt,
        Guid? userId = null,
        Guid? customerAccountId = null)
    {
        if (string.IsNullOrWhiteSpace(tokenHash))
            throw new DomainException("O hash do refresh token é obrigatório.");

        if (expiresAt <= DateTimeOffset.UtcNow)
            throw new DomainException("A expiração do refresh token deve ser futura.");

        if (userId is null && customerAccountId is null)
            throw new DomainException("O refresh token deve pertencer a um usuário ou cliente.");

        if (userId is not null && customerAccountId is not null)
            throw new DomainException("O refresh token deve pertencer a apenas um titular.");

        return new RefreshToken
        {
            TokenHash = tokenHash,
            ExpiresAt = expiresAt,
            UserId = userId,
            CustomerAccountId = customerAccountId
        };
    }

    public void Revoke()
    {
        if (RevokedAt is not null)
            return;

        RevokedAt = DateTimeOffset.UtcNow;
        MarkAsUpdated();
    }
}
