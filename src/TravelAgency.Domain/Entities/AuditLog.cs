using TravelAgency.Domain.Common;

namespace TravelAgency.Domain.Entities;

public sealed class AuditLog : BaseEntity
{
    public Guid? UserId { get; private set; }
    public User? User { get; private set; }
    public Guid? CustomerAccountId { get; private set; }
    public CustomerAccount? CustomerAccount { get; private set; }
    public string Action { get; private set; } = null!;
    public string EntityName { get; private set; } = null!;
    public Guid EntityId { get; private set; }
    public string? BeforeJson { get; private set; }
    public string? AfterJson { get; private set; }
    public string? IpAddress { get; private set; }
    public string? UserAgent { get; private set; }

    private AuditLog()
    {
    }

    public static AuditLog Create(
        string action,
        string entityName,
        Guid entityId,
        Guid? userId = null,
        Guid? customerAccountId = null,
        string? beforeJson = null,
        string? afterJson = null,
        string? ipAddress = null,
        string? userAgent = null)
    {
        if (string.IsNullOrWhiteSpace(action))
            throw new DomainException("A ação do log é obrigatória.");

        if (string.IsNullOrWhiteSpace(entityName))
            throw new DomainException("O nome da entidade do log é obrigatório.");

        if (entityId == Guid.Empty)
            throw new DomainException("O identificador da entidade do log é obrigatório.");

        return new AuditLog
        {
            Action = action.Trim(),
            EntityName = entityName.Trim(),
            EntityId = entityId,
            UserId = userId,
            CustomerAccountId = customerAccountId,
            BeforeJson = beforeJson,
            AfterJson = afterJson,
            IpAddress = ipAddress?.Trim(),
            UserAgent = userAgent?.Trim()
        };
    }
}
