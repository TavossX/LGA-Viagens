using TravelAgency.Application.Features.UsefulContacts;

namespace TravelAgency.Application.Features.TravelPackages;

public sealed record TravelPackageFullDto(
    TravelPackageDetailsDto Package,
    IReadOnlyList<PackageItemDto> Items,
    IReadOnlyList<string> ImageUrls,
    IReadOnlyList<VoucherTemplateDto> Vouchers,
    IReadOnlyList<UsefulContactDto> Contacts,
    IReadOnlyList<DocumentDto> Documents,
    SyncMetadataDto SyncMeta);

public sealed record VoucherTemplateDto(
    Guid? ReservationItemId,
    Guid? PackageItemId,
    string Type,
    string Code,
    string QrPayload,
    DateTimeOffset ValidFrom,
    DateTimeOffset ValidUntil,
    string SnapshotJson);

public sealed record DocumentDto(
    Guid Id,
    string Title,
    string Url,
    string MimeType,
    long SizeBytes);

public sealed record SyncMetadataDto(
    int Version,
    string ETag,
    DateTimeOffset? ExpiresAt,
    DateTimeOffset LastModified,
    DateTimeOffset DownloadedAt);

public sealed record SyncStatusDto(
    int ServerVersion,
    string ETag,
    DateTimeOffset? ExpiresAt,
    bool HasUpdates,
    DateTimeOffset? LastModified);

public sealed record DownloadUrlsDto(
    string PackageCoverUrl,
    IReadOnlyList<ItemDownloadUrl> Items,
    IReadOnlyList<string> DocumentUrls);

public sealed record ItemDownloadUrl(
    Guid PackageItemId,
    string ImageUrl,
    string? VoucherPdfUrl,
    string? DocumentUrl);

public sealed record SyncRequest(
    IReadOnlyList<SyncItem> Items);

public sealed record SyncItem(
    string EntityType,
    string EntityRemoteId,
    int LocalVersion,
    string ETag);

public sealed record SyncResponse(
    IReadOnlyList<SyncDelta> Deltas,
    IReadOnlyList<string> DeletedEntityIds);

public sealed record SyncDelta(
    string EntityType,
    string EntityRemoteId,
    int ServerVersion,
    string ETag,
    string Operation, // "upsert" | "delete"
    object? Payload);