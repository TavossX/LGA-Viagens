using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.ClientAccess;

public sealed record ClientTravelAccessDto(
    Guid Id,
    Guid CustomerId,
    string CustomerName,
    string? CustomerEmail,
    Guid TravelPackageId,
    string PackageTitle,
    ClientAccessStatus Status,
    DateTimeOffset GrantedAt,
    DateTimeOffset? ExpiresAt,
    bool IsAccessible);

public sealed record GrantClientAccessRequest(
    Guid CustomerId,
    DateTimeOffset? ExpiresAt);
