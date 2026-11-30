using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.TravelPackages;

public sealed class ChangePackageStatusDto
{
    public PackageStatus Status { get; set; }
}
