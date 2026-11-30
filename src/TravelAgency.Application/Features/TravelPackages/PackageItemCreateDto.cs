using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.TravelPackages;

public sealed class PackageItemCreateDto
{
    public Guid? Id { get; set; }
    public ItemType Type { get; set; }
    public string Title { get; set; } = null!;
    public string? Description { get; set; }
    public DateTimeOffset? StartAt { get; set; }
    public DateTimeOffset? EndAt { get; set; }
    public string? Location { get; set; }
    public Guid? SupplierId { get; set; }
    public string? ConfirmationCode { get; set; }
    public int SortOrder { get; set; }
    public decimal? Price { get; set; }
    public string? Currency { get; set; }
    public bool IsIncluded { get; set; } = true;
    public string? DetailsJson { get; set; }
    public bool IsVisibleToClient { get; set; }
    public string? VoucherStorageKey { get; set; }
    public string? VoucherFileName { get; set; }
}
