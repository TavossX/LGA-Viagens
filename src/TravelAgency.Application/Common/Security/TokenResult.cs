namespace TravelAgency.Application.Common.Security;

public sealed record TokenResult(string AccessToken, DateTimeOffset ExpiresAt);
