namespace TravelAgency.Application.Features.Auth;

public sealed record LoginResponse(
    string AccessToken,
    string TokenType,
    DateTimeOffset ExpiresAt,
    Guid SubjectId,
    string Name,
    string Email,
    string Role);
