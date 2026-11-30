using Microsoft.EntityFrameworkCore;
using Npgsql;
using TravelAgency.Application.Common.Security;
using TravelAgency.Application.Common.Validation;
using TravelAgency.Application.Features.Auth;
using TravelAgency.Domain.Entities;
using TravelAgency.Domain.Enums;
using TravelAgency.Infrastructure.Persistence;

namespace TravelAgency.Infrastructure.Services;

public sealed class AuthService(
    AppDbContext dbContext,
    IPasswordHasherService passwordHasher,
    ITokenService tokenService) : IAuthService
{
    public async Task<LoginResponse?> StaffLoginAsync(
        StaffLoginRequest request,
        CancellationToken cancellationToken = default)
    {
        var email = request.Email.Trim().ToLowerInvariant();

        var user = await dbContext.Users
            .FirstOrDefaultAsync(x => x.Email == email && x.IsActive, cancellationToken);

        if (user is null || !passwordHasher.Verify(request.Password, user.PasswordHash))
            return null;

        user.RegisterLogin();
        await dbContext.SaveChangesAsync(cancellationToken);

        var token = tokenService.CreateStaffToken(user);

        return new LoginResponse(
            token.AccessToken,
            "Bearer",
            token.ExpiresAt,
            user.Id,
            user.Name,
            user.Email,
            user.Role.ToString());
    }

    public async Task<LoginResponse?> CustomerLoginAsync(
        CustomerLoginRequest request,
        CancellationToken cancellationToken = default)
    {
        var email = request.Email.Trim().ToLowerInvariant();

        var account = await dbContext.CustomerAccounts
            .Include(x => x.Customer)
            .FirstOrDefaultAsync(
                x => x.Email == email && x.IsActive && x.Customer.IsActive,
                cancellationToken);

        if (account is null || !passwordHasher.Verify(request.Password, account.PasswordHash))
            return null;

        account.RegisterLogin();
        await dbContext.SaveChangesAsync(cancellationToken);

        var token = tokenService.CreateCustomerToken(account);

        return new LoginResponse(
            token.AccessToken,
            "Bearer",
            token.ExpiresAt,
            account.Id,
            account.Customer.FullName,
            account.Email,
            "Customer");
    }

    public async Task<LoginResponse?> RegisterCustomerAsync(
        CustomerRegisterRequest request,
        CancellationToken cancellationToken = default)
    {
        var email = request.Email.Trim().ToLowerInvariant();
        var cpf = CpfValidator.Normalize(request.Cpf);
        var phone = BrazilianPhoneNormalizer.TryNormalize(request.Phone, out var normalizedPhone)
            ? normalizedPhone
            : BrazilianPhoneNormalizer.Normalize(request.Phone);

        var customer = Customer.Create(
            request.FullName,
            email,
            phone,
            cpf,
            DocumentType.Cpf);

        var account = CustomerAccount.Create(
            customer.Id,
            email,
            passwordHasher.Hash(request.Password),
            phone);

        account.RegisterLogin();

        dbContext.Customers.Add(customer);
        dbContext.CustomerAccounts.Add(account);

        try
        {
            await dbContext.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateException exception)
            when (exception.InnerException is PostgresException
                  {
                      SqlState: PostgresErrorCodes.UniqueViolation
                  })
        {
            return null;
        }

        var persistedAccount = await dbContext.CustomerAccounts
            .Include(x => x.Customer)
            .SingleAsync(x => x.Id == account.Id, cancellationToken);

        var token = tokenService.CreateCustomerToken(persistedAccount);

        return new LoginResponse(
            token.AccessToken,
            "Bearer",
            token.ExpiresAt,
            persistedAccount.Id,
            persistedAccount.Customer.FullName,
            persistedAccount.Email,
            "Customer");
    }
}
