namespace TravelAgency.Application.Features.TourTemplates;

public interface ITourTemplateCommandService
{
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

    Task ActivateAsync(
        Guid id,
        CancellationToken cancellationToken = default);

    Task DeactivateAsync(
        Guid id,
        CancellationToken cancellationToken = default);
}