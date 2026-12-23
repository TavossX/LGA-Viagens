using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.TravelPackages;

public sealed class TravelPackageQuery
{
    public string? Search { get; set; }
    public string? Destination { get; set; }
    public PackageStatus? Status { get; set; }
    public decimal? MinPrice { get; set; }
    public decimal? MaxPrice { get; set; }
    public string? Sort { get; set; }
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 20;
}
