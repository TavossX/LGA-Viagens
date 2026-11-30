using Microsoft.EntityFrameworkCore;
using TravelAgency.Application.Common.Models;
using TravelAgency.Application.Features.Customers;
using TravelAgency.Domain.Entities;
using TravelAgency.Infrastructure.Persistence;

namespace TravelAgency.Infrastructure.Services;

public sealed class CustomerDirectoryService(AppDbContext dbContext) : ICustomerDirectoryService
{
    private const int MaxPageSize = 100;

    public async Task<PagedResult<CustomerSummaryDto>> GetAllAsync(
        CustomerQuery query,
        CancellationToken cancellationToken = default)
    {
        var page = Math.Clamp(query.Page, 1, 100_000);
        var pageSize = Math.Clamp(query.PageSize, 1, MaxPageSize);

        IQueryable<Customer> customers = dbContext.Customers.AsNoTracking();

        if (!string.IsNullOrWhiteSpace(query.Search))
        {
            var term = query.Search.Trim();
            var pattern = $"%{term}%";
            var digits = new string(term.Where(char.IsDigit).ToArray());

            customers = customers.Where(x =>
                EF.Functions.ILike(x.FullName, pattern) ||
                (x.Email != null && EF.Functions.ILike(x.Email, pattern)) ||
                (x.Phone != null &&
                    (EF.Functions.ILike(x.Phone, pattern) ||
                     (digits.Length > 0 && x.Phone.Contains(digits)))) ||
                (x.Document != null &&
                    (EF.Functions.ILike(x.Document, pattern) ||
                     (digits.Length > 0 && x.Document.Contains(digits)))));
        }

        var totalItems = await customers.CountAsync(cancellationToken);

        var items = await customers
            .OrderByDescending(x => x.CreatedAt)
            .ThenBy(x => x.FullName)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Select(x => new CustomerSummaryDto(
                x.Id,
                x.FullName,
                x.Email,
                x.Phone,
                x.Document,
                x.DocumentType,
                x.CreatedAt,
                x.Reservations.Count,
                x.IsActive))
            .ToListAsync(cancellationToken);

        return new PagedResult<CustomerSummaryDto>(items, page, pageSize, totalItems);
    }
}
