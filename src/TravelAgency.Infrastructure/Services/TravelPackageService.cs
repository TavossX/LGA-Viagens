using Microsoft.EntityFrameworkCore;
using TravelAgency.Application.Common.Models;
using TravelAgency.Application.Features.TravelPackages;
using TravelAgency.Domain.Entities;
using TravelAgency.Domain.Enums;
using TravelAgency.Infrastructure.Persistence;

namespace TravelAgency.Infrastructure.Services;

public sealed class TravelPackageService(AppDbContext dbContext) : ITravelPackageService
{
    private const int MaxPageSize = 100;

    public Task<PagedResult<TravelPackageSummaryDto>> GetPublishedAsync(
        TravelPackageQuery query,
        CancellationToken cancellationToken = default)
    {
        return GetPagedAsync(query, publishedOnly: true, cancellationToken);
    }

    public Task<PagedResult<TravelPackageSummaryDto>> GetAllAsync(
        TravelPackageQuery query,
        CancellationToken cancellationToken = default)
    {
        return GetPagedAsync(query, publishedOnly: false, cancellationToken);
    }

    public Task<TravelPackageDetailsDto?> GetPublishedByIdAsync(
        Guid id,
        CancellationToken cancellationToken = default)
    {
        return GetByIdAsync(id, publishedOnly: true, cancellationToken);
    }

    public Task<TravelPackageDetailsDto?> GetByIdAsync(
        Guid id,
        CancellationToken cancellationToken = default)
    {
        return GetByIdAsync(id, publishedOnly: false, cancellationToken);
    }

    private async Task<PagedResult<TravelPackageSummaryDto>> GetPagedAsync(
        TravelPackageQuery query,
        bool publishedOnly,
        CancellationToken cancellationToken)
    {
        var page = Math.Clamp(query.Page, 1, 100_000);
        var pageSize = Math.Clamp(query.PageSize, 1, MaxPageSize);

        IQueryable<TravelPackage> packages = dbContext.TravelPackages.AsNoTracking();

        if (publishedOnly)
            packages = packages.Where(x => x.Status == PackageStatus.Published);
        else if (query.Status.HasValue)
            packages = packages.Where(x => x.Status == query.Status.Value);

        packages = ApplyFilters(packages, query);

        var totalItems = await packages.CountAsync(cancellationToken);

        var items = await packages
            .OrderBy(x => x.StartDate)
            .ThenBy(x => x.Title)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Select(x => new TravelPackageSummaryDto(
                x.Id,
                x.Code,
                x.Title,
                x.Slug,
                x.Destination,
                x.Country,
                x.StartDate,
                x.EndDate,
                x.BasePrice,
                x.Currency,
                x.Capacity,
                x.Status,
                x.CoverImageUrl,
                x.Items.Count))
            .ToListAsync(cancellationToken);

        return new PagedResult<TravelPackageSummaryDto>(items, page, pageSize, totalItems);
    }

    private async Task<TravelPackageDetailsDto?> GetByIdAsync(
        Guid id,
        bool publishedOnly,
        CancellationToken cancellationToken)
    {
        IQueryable<TravelPackage> packages = dbContext.TravelPackages.AsNoTracking();

        if (publishedOnly)
            packages = packages.Where(x => x.Status == PackageStatus.Published);

        return await packages
            .Where(x => x.Id == id)
            .Select(x => new TravelPackageDetailsDto(
                x.Id,
                x.Code,
                x.Title,
                x.Slug,
                x.Description,
                x.Destination,
                x.Country,
                x.StartDate,
                x.EndDate,
                x.BasePrice,
                x.Currency,
                x.Capacity,
                x.Status,
                x.CoverImageUrl,
                x.Items
                    .OrderBy(i => i.SortOrder)
                    .Select(i => new PackageItemDto(
                        i.Id,
                        i.Type,
                        i.Title,
                        i.Description,
                        i.StartAt,
                        i.EndAt,
                        i.Location,
                        i.ConfirmationCode,
                        i.SortOrder,
                        i.Price,
                        i.Currency,
                        i.IsIncluded,
                        i.IsVisibleToClient,
                        i.VoucherStorageKey,
                        i.VoucherFileName))
                    .ToList()))
            .SingleOrDefaultAsync(cancellationToken);
    }

    private static IQueryable<TravelPackage> ApplyFilters(
        IQueryable<TravelPackage> packages,
        TravelPackageQuery query)
    {
        if (!string.IsNullOrWhiteSpace(query.Search))
        {
            var pattern = $"%{query.Search.Trim()}%";
            packages = packages.Where(x =>
                EF.Functions.ILike(x.Title, pattern) ||
                EF.Functions.ILike(x.Code, pattern) ||
                EF.Functions.ILike(x.Destination, pattern));
        }

        if (!string.IsNullOrWhiteSpace(query.Destination))
        {
            var pattern = $"%{query.Destination.Trim()}%";
            packages = packages.Where(x => EF.Functions.ILike(x.Destination, pattern));
        }

        return packages;
    }
}
