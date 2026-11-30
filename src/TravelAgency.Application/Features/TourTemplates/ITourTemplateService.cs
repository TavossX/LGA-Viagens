using TravelAgency.Application.Common.Models;
using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.TourTemplates;

public interface ITourTemplateService
{
    Task<PagedResult<TourTemplateDto>> GetAllAsync(
        TourTemplateQuery query,
        CancellationToken cancellationToken = default);

    Task<TourTemplateDto?> GetByIdAsync(
        Guid id,
        CancellationToken cancellationToken = default);

    Task<Guid> CreateAsync(
        TourTemplateCreateDto dto,
        CancellationToken cancellationToken = default);

    Task UpdateAsync(
        Guid id,
        TourTemplateUpdateDto dto,
        CancellationToken cancellationToken = default);

    Task DeleteAsync(
        Guid id,
        CancellationToken cancellationToken = default);
}

public sealed record TourTemplateQuery(
    string? Search,
    ItemType? Type,
    bool? IsActive,
    int Page = 1,
    int PageSize = 20);