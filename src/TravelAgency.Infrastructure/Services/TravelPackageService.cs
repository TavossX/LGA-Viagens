using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using TravelAgency.Application.Common.Models;
using TravelAgency.Application.Features.TravelPackages;
using TravelAgency.Application.Features.UsefulContacts;
using TravelAgency.Domain.Entities;
using TravelAgency.Domain.Enums;
using TravelAgency.Infrastructure.Persistence;

namespace TravelAgency.Infrastructure.Services;

public sealed class TravelPackageService(
    AppDbContext dbContext,
    IConfiguration configuration) : ITravelPackageService
{
    private const int MaxPageSize = 100;
    private const int OfflineMaxValidityDays = 30;
    private readonly string _supabaseUrl = configuration["Supabase:Url"] ?? "";
    private readonly string _supabaseBucket = configuration["Supabase:StorageBucket"] ?? "package-images";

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

    public Task<PagedResult<PublicTravelPackageSummaryDto>> GetPublishedPublicAsync(
        TravelPackageQuery query,
        CancellationToken cancellationToken = default)
    {
        return GetPublicPagedAsync(query, cancellationToken);
    }

    public Task<PublicTravelPackageDetailsDto?> GetPublishedPublicByIdAsync(
        Guid id,
        CancellationToken cancellationToken = default)
    {
        return GetPublicDetailsAsync(id, slug: null, cancellationToken);
    }

    public Task<PublicTravelPackageDetailsDto?> GetPublishedPublicBySlugAsync(
        string slug,
        CancellationToken cancellationToken = default)
    {
        return GetPublicDetailsAsync(id: null, slug, cancellationToken);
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

        var items = await ApplyOrdering(packages, query.Sort)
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

    private async Task<PagedResult<PublicTravelPackageSummaryDto>> GetPublicPagedAsync(
        TravelPackageQuery query,
        CancellationToken cancellationToken)
    {
        var page = Math.Clamp(query.Page, 1, 100_000);
        var pageSize = Math.Clamp(query.PageSize, 1, MaxPageSize);

        var packages = ApplyFilters(
            dbContext.TravelPackages.AsNoTracking().Where(x => x.Status == PackageStatus.Published),
            query);

        var totalItems = await packages.CountAsync(cancellationToken);

        var items = await ApplyOrdering(packages, query.Sort)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Select(x => new PublicTravelPackageSummaryDto(
                x.Id,
                x.Title,
                x.Slug,
                x.Destination,
                x.Country,
                x.StartDate,
                x.EndDate,
                x.BasePrice,
                x.Currency,
                x.Capacity,
                x.CoverImageUrl,
                x.Items.Count(i => !i.IsDeleted && i.IsVisibleToClient)))
            .ToListAsync(cancellationToken);

        return new PagedResult<PublicTravelPackageSummaryDto>(items, page, pageSize, totalItems);
    }

    private async Task<PublicTravelPackageDetailsDto?> GetPublicDetailsAsync(
        Guid? id,
        string? slug,
        CancellationToken cancellationToken)
    {
        IQueryable<TravelPackage> packages = dbContext.TravelPackages
            .AsNoTracking()
            .Where(x => x.Status == PackageStatus.Published);

        if (id.HasValue)
            packages = packages.Where(x => x.Id == id.Value);
        else if (!string.IsNullOrWhiteSpace(slug))
        {
            var normalizedSlug = slug.Trim().ToLowerInvariant();
            packages = packages.Where(x => x.Slug == normalizedSlug);
        }
        else
            return null;

        return await packages
            .Select(x => new PublicTravelPackageDetailsDto(
                x.Id,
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
                x.CoverImageUrl,
                x.Items
                    .Where(i => !i.IsDeleted && i.IsVisibleToClient)
                    .OrderBy(i => i.SortOrder)
                    .Select(i => new PublicPackageItemDto(
                        i.Id,
                        i.Type,
                        i.Title,
                        i.Description,
                        i.StartAt,
                        i.EndAt,
                        i.Location,
                        i.SortOrder,
                        i.Price,
                        i.Currency,
                        i.IsIncluded))
                    .ToList()))
            .SingleOrDefaultAsync(cancellationToken);
    }

    private static IQueryable<TravelPackage> ApplyOrdering(
        IQueryable<TravelPackage> packages,
        string? sort)
    {
        return sort?.Trim().ToLowerInvariant() switch
        {
            "price_asc" => packages.OrderBy(x => x.BasePrice).ThenBy(x => x.StartDate),
            "price_desc" => packages.OrderByDescending(x => x.BasePrice).ThenBy(x => x.StartDate),
            "date_desc" => packages.OrderByDescending(x => x.StartDate).ThenBy(x => x.Title),
            _ => packages.OrderBy(x => x.StartDate).ThenBy(x => x.Title),
        };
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

        if (query.MinPrice.HasValue)
            packages = packages.Where(x => x.BasePrice >= query.MinPrice.Value);

        if (query.MaxPrice.HasValue)
            packages = packages.Where(x => x.BasePrice <= query.MaxPrice.Value);

        return packages;
    }

    public async Task<TravelPackageFullDto?> GetPublishedFullAsync(
        Guid id,
        Guid customerId,
        CancellationToken cancellationToken = default)
    {
        var access = await FindActiveAccessAsync(id, customerId, cancellationToken);
        if (access is null)
            return null;

        var package = await dbContext.TravelPackages
            .AsNoTracking()
            .Where(x => x.Id == id && x.Status == PackageStatus.Published)
            .Select(x => new
            {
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
                Items = x.Items
                    .Where(i => !i.IsDeleted && i.IsVisibleToClient)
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
                    .ToList()
            })
            .SingleOrDefaultAsync(cancellationToken);

        if (package is null)
            return null;

        var imageUrls = new List<string>();
        var coverUrl = ResolveStorageUrl(package.CoverImageUrl);
        if (coverUrl is not null)
            imageUrls.Add(coverUrl);

        var vouchers = await dbContext.Vouchers
            .AsNoTracking()
            .Where(x => x.Reservation.TravelPackageId == package.Id
                        && x.Reservation.CustomerId == customerId
                        && !x.IsDeleted)
            .Select(x => new
            {
                x.ReservationItemId,
                PackageItemId = x.ReservationItem != null
                    ? x.ReservationItem.PackageItemId
                    : null,
                x.Type,
                x.Code,
                x.QrPayload,
                x.ValidFrom,
                x.ValidUntil,
                x.SnapshotJson
            })
            .ToListAsync(cancellationToken);

        var vouchersDto = vouchers.Select(x => new VoucherTemplateDto(
            x.ReservationItemId,
            x.PackageItemId,
            x.Type.ToString(),
            x.Code,
            x.QrPayload,
            x.ValidFrom,
            x.ValidUntil,
            x.SnapshotJson)).ToList();

        var contacts = await dbContext.UsefulContacts
            .AsNoTracking()
            .Where(x => x.Reservation.TravelPackageId == package.Id
                        && x.Reservation.CustomerId == customerId
                        && x.IsVisibleToClient
                        && !x.IsDeleted)
            .OrderBy(x => x.SortOrder)
            .ThenBy(x => x.Name)
            .Select(x => new UsefulContactDto(
                x.Id,
                x.ReservationId,
                x.Name,
                x.Role,
                x.Phone,
                x.Email,
                x.WhatsApp,
                x.Notes,
                x.Type,
                x.SortOrder,
                x.IsVisibleToClient))
            .ToListAsync(cancellationToken);

        var syncState = await BuildSyncStateAsync(package.Id, customerId, access.ExpiresAt, cancellationToken);

        return new TravelPackageFullDto(
            Package: new TravelPackageDetailsDto(
                package.Id,
                package.Code,
                package.Title,
                package.Slug,
                package.Description,
                package.Destination,
                package.Country,
                package.StartDate,
                package.EndDate,
                package.BasePrice,
                package.Currency,
                package.Capacity,
                package.Status,
                package.CoverImageUrl,
                package.Items),
            Items: package.Items,
            ImageUrls: imageUrls,
            Vouchers: vouchersDto,
            Contacts: contacts,
            Documents: [],
            SyncMeta: new SyncMetadataDto(
                Version: syncState.Version,
                ETag: syncState.ETag,
                ExpiresAt: syncState.ExpiresAt,
                LastModified: syncState.LastModified,
                DownloadedAt: DateTimeOffset.MinValue));
    }

    public async Task<SyncStatusDto?> GetSyncStatusAsync(
        Guid id,
        Guid customerId,
        string? clientEtag = null,
        CancellationToken cancellationToken = default)
    {
        var access = await FindActiveAccessAsync(id, customerId, cancellationToken);
        if (access is null)
            return null;

        var packageExists = await dbContext.TravelPackages
            .AsNoTracking()
            .AnyAsync(x => x.Id == id, cancellationToken);

        if (!packageExists)
            return null;

        var syncState = await BuildSyncStateAsync(id, customerId, access.ExpiresAt, cancellationToken);

        return new SyncStatusDto(
            ServerVersion: syncState.Version,
            ETag: syncState.ETag,
            ExpiresAt: syncState.ExpiresAt,
            HasUpdates: !string.Equals(clientEtag, syncState.ETag, StringComparison.Ordinal),
            LastModified: syncState.LastModified);
    }

    public async Task<DownloadUrlsDto?> GetDownloadUrlsAsync(
        Guid id,
        Guid customerId,
        CancellationToken cancellationToken = default)
    {
        var access = await FindActiveAccessAsync(id, customerId, cancellationToken);
        if (access is null)
            return null;

        var package = await dbContext.TravelPackages
            .AsNoTracking()
            .Where(x => x.Id == id)
            .Select(x => new
            {
                x.CoverImageUrl,
                Items = x.Items
                    .Where(i => !i.IsDeleted && i.IsVisibleToClient)
                    .Select(i => new { i.Id, i.VoucherStorageKey })
                    .ToList()
            })
            .SingleOrDefaultAsync(cancellationToken);

        if (package is null)
            return null;

        var itemUrls = package.Items
            .Where(i => !string.IsNullOrWhiteSpace(i.VoucherStorageKey))
            .Select(i => new
            {
                i.Id,
                VoucherUrl = ResolveStorageUrl(i.VoucherStorageKey)
            })
            .Where(x => x.VoucherUrl is not null)
            .Select(x => new ItemDownloadUrl(
                x.Id,
                ImageUrl: "",
                VoucherPdfUrl: x.VoucherUrl,
                DocumentUrl: null))
            .ToList();

        return new DownloadUrlsDto(
            PackageCoverUrl: ResolveStorageUrl(package.CoverImageUrl) ?? "",
            Items: itemUrls,
            DocumentUrls: []);
    }

    private sealed record ActiveAccess(DateTimeOffset? ExpiresAt);

    private sealed record SyncState(
        string ETag,
        int Version,
        DateTimeOffset LastModified,
        DateTimeOffset? ExpiresAt);

    private async Task<ActiveAccess?> FindActiveAccessAsync(
        Guid packageId,
        Guid customerId,
        CancellationToken cancellationToken)
    {
        if (customerId == Guid.Empty)
            return null;

        var now = DateTimeOffset.UtcNow;

        return await dbContext.ClientTravelAccesses
            .AsNoTracking()
            .Where(
                x => x.CustomerId == customerId
                     && x.TravelPackageId == packageId
                     && !x.IsDeleted
                     && x.Status == ClientAccessStatus.Active
                     && (!x.ExpiresAt.HasValue || x.ExpiresAt > now))
            .Select(x => new ActiveAccess(x.ExpiresAt))
            .FirstOrDefaultAsync(cancellationToken);
    }

    private async Task<SyncState> BuildSyncStateAsync(
        Guid packageId,
        Guid customerId,
        DateTimeOffset? expiresAt,
        CancellationToken cancellationToken)
    {
        var package = await dbContext.TravelPackages
            .AsNoTracking()
            .Where(x => x.Id == packageId)
            .Select(x => new { x.UpdatedAt, x.CreatedAt })
            .SingleAsync(cancellationToken);

        var timestamps = new List<DateTimeOffset> { package.UpdatedAt ?? package.CreatedAt };

        var itemTimestamps = await dbContext.PackageItems
            .AsNoTracking()
            .Where(x => x.TravelPackageId == packageId && !x.IsDeleted)
            .Select(x => new { x.UpdatedAt, x.CreatedAt })
            .ToListAsync(cancellationToken);
        timestamps.AddRange(itemTimestamps.Select(x => x.UpdatedAt ?? x.CreatedAt));

        var voucherTimestamps = await dbContext.Vouchers
            .AsNoTracking()
            .Where(x => x.Reservation.TravelPackageId == packageId
                        && x.Reservation.CustomerId == customerId
                        && !x.IsDeleted)
            .Select(x => new { x.UpdatedAt, x.CreatedAt })
            .ToListAsync(cancellationToken);
        timestamps.AddRange(voucherTimestamps.Select(x => x.UpdatedAt ?? x.CreatedAt));

        var contactTimestamps = await dbContext.UsefulContacts
            .AsNoTracking()
            .Where(x => x.Reservation.TravelPackageId == packageId
                        && x.Reservation.CustomerId == customerId
                        && !x.IsDeleted)
            .Select(x => new { x.UpdatedAt, x.CreatedAt })
            .ToListAsync(cancellationToken);
        timestamps.AddRange(contactTimestamps.Select(x => x.UpdatedAt ?? x.CreatedAt));

        var lastModified = timestamps.Max();
        var etag = $"\"{packageId:N}-{lastModified.UtcTicks}\"";

        // Offline content always requires online revalidation within 30 days.
        var maxOfflineExpiry = DateTimeOffset.UtcNow.AddDays(OfflineMaxValidityDays);
        var effectiveExpiry = expiresAt.HasValue && expiresAt.Value < maxOfflineExpiry
            ? expiresAt.Value
            : maxOfflineExpiry;

        return new SyncState(
            ETag: etag,
            Version: ComputeStableVersion(etag),
            LastModified: lastModified,
            ExpiresAt: effectiveExpiry);
    }

    private static int ComputeStableVersion(string value)
    {
        uint hash = 2166136261;

        foreach (var character in value)
        {
            hash ^= character;
            hash *= 16777619;
        }

        return (int)(hash & 0x7FFFFFFF);
    }

    private string? ResolveStorageUrl(string? value)
    {
        if (string.IsNullOrWhiteSpace(value))
            return null;

        var trimmed = value.Trim();

        if (trimmed.StartsWith("http://", StringComparison.OrdinalIgnoreCase)
            || trimmed.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
        {
            return trimmed;
        }

        if (string.IsNullOrWhiteSpace(_supabaseUrl) || string.IsNullOrWhiteSpace(_supabaseBucket))
            return null;

        return $"{_supabaseUrl.TrimEnd('/')}/storage/v1/object/public/{_supabaseBucket}/{trimmed.TrimStart('/')}";
    }
}