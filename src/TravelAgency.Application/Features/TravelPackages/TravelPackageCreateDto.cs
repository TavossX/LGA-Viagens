using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.TravelPackages;

public sealed class TravelPackageCreateDto
{
    public string Code { get; set; } = null!;
    public string Title { get; set; } = null!;
    public string Slug { get; set; } = null!;
    public string? Description { get; set; }
    public string Destination { get; set; } = null!;
    public string Country { get; set; } = null!;
    public DateOnly StartDate { get; set; }
    public DateOnly EndDate { get; set; }
    public decimal BasePrice { get; set; }
    public string Currency { get; set; } = "BRL";
    public int Capacity { get; set; }
    public PackageStatus Status { get; set; }
    public string? CoverImageUrl { get; set; }
    public string? MetadataJson { get; set; }
    public List<PackageItemCreateDto> Items { get; set; } = [];
}

public sealed record DuplicateTravelPackageRequest(
    string NewCode,
    string NewTitle,
    DateOnly NewStartDate,
    DateOnly NewEndDate);
