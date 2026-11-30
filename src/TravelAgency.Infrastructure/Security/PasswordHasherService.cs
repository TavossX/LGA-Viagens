using Microsoft.AspNetCore.Identity;
using TravelAgency.Application.Common.Security;

namespace TravelAgency.Infrastructure.Security;

public sealed class PasswordHasherService : IPasswordHasherService
{
    private static readonly object HasherUser = new();
    private readonly PasswordHasher<object> _hasher = new();

    public string Hash(string password)
    {
        return _hasher.HashPassword(HasherUser, password);
    }

    public bool Verify(string password, string passwordHash)
    {
        var result = _hasher.VerifyHashedPassword(HasherUser, passwordHash, password);
        return result is PasswordVerificationResult.Success
            or PasswordVerificationResult.SuccessRehashNeeded;
    }
}
