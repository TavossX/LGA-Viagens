using Microsoft.EntityFrameworkCore;
using TravelAgency.Application.Features.Customers;
using TravelAgency.Domain.Common;
using TravelAgency.Domain.Entities;
using TravelAgency.Domain.Enums;
using TravelAgency.Infrastructure.Persistence;

namespace TravelAgency.Infrastructure.Services;

public sealed class CustomerCommandService(AppDbContext dbContext) : ICustomerCommandService
{
    public async Task<Guid> CreateAsync(
        CustomerCreateDto dto,
        CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(dto.FullName))
            throw new DomainException("O nome do cliente é obrigatório.");

        var email = dto.Email?.Trim().ToLowerInvariant();
        var phone = dto.Phone?.Trim();
        var document = dto.Document?.Trim();

        if (!string.IsNullOrWhiteSpace(email))
        {
            var exists = await dbContext.Customers
                .AnyAsync(x => x.Email == email && !x.IsDeleted, cancellationToken);

            if (exists)
                throw new DomainException("Já existe um cliente com este e-mail.");
        }

        if (!string.IsNullOrWhiteSpace(document) && dto.DocumentType.HasValue)
        {
            var exists = await dbContext.Customers
                .AnyAsync(x => x.Document == document && x.DocumentType == dto.DocumentType && !x.IsDeleted, cancellationToken);

            if (exists)
                throw new DomainException("Já existe um cliente com este documento.");
        }

        var customer = Customer.Create(
            dto.FullName.Trim(),
            email,
            phone,
            document,
            dto.DocumentType,
            dto.BirthDate,
            dto.Notes?.Trim());

        dbContext.Customers.Add(customer);
        await dbContext.SaveChangesAsync(cancellationToken);

        return customer.Id;
    }

    public async Task UpdateAsync(
        Guid id,
        CustomerUpdateDto dto,
        CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(dto.FullName))
            throw new DomainException("O nome do cliente é obrigatório.");

        var customer = await dbContext.Customers
            .FirstOrDefaultAsync(x => x.Id == id && !x.IsDeleted, cancellationToken);

        if (customer is null)
            throw new DomainException("Cliente não encontrado.");

        var email = dto.Email?.Trim().ToLowerInvariant();
        var phone = dto.Phone?.Trim();
        var document = dto.Document?.Trim();

        if (!string.IsNullOrWhiteSpace(email) && email != customer.Email)
        {
            var exists = await dbContext.Customers
                .AnyAsync(x => x.Email == email && x.Id != id && !x.IsDeleted, cancellationToken);

            if (exists)
                throw new DomainException("Já existe um cliente com este e-mail.");
        }

        if (!string.IsNullOrWhiteSpace(document) && dto.DocumentType.HasValue &&
            (document != customer.Document || dto.DocumentType != customer.DocumentType))
        {
            var exists = await dbContext.Customers
                .AnyAsync(x => x.Document == document && x.DocumentType == dto.DocumentType && x.Id != id && !x.IsDeleted, cancellationToken);

            if (exists)
                throw new DomainException("Já existe um cliente com este documento.");
        }

        customer.Update(
            dto.FullName.Trim(),
            email,
            phone,
            document,
            dto.DocumentType,
            dto.BirthDate,
            dto.Notes?.Trim());

        await dbContext.SaveChangesAsync(cancellationToken);
    }

    public async Task ActivateAsync(
        Guid id,
        CancellationToken cancellationToken = default)
    {
        var customer = await dbContext.Customers
            .FirstOrDefaultAsync(x => x.Id == id && !x.IsDeleted, cancellationToken);

        if (customer is null)
            throw new DomainException("Cliente não encontrado.");

        customer.Activate();
        await dbContext.SaveChangesAsync(cancellationToken);
    }

    public async Task DeactivateAsync(
        Guid id,
        CancellationToken cancellationToken = default)
    {
        var customer = await dbContext.Customers
            .FirstOrDefaultAsync(x => x.Id == id && !x.IsDeleted, cancellationToken);

        if (customer is null)
            throw new DomainException("Cliente não encontrado.");

        customer.Deactivate();
        await dbContext.SaveChangesAsync(cancellationToken);
    }

    public async Task DeleteAsync(
        Guid id,
        CancellationToken cancellationToken = default)
    {
        var customer = await dbContext.Customers
            .FirstOrDefaultAsync(x => x.Id == id && !x.IsDeleted, cancellationToken);

        if (customer is null)
            throw new DomainException("Cliente não encontrado.");

        customer.SoftDelete();
        await dbContext.SaveChangesAsync(cancellationToken);
    }
}