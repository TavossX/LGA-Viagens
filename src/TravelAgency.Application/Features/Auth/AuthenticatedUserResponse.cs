namespace TravelAgency.Application.Features.Auth;

public sealed record AuthenticatedUserResponse(
    string? Id,
    string? Name,
    string? Email,
    string? Role,
    string? TokenType,
    string? CustomerId);
