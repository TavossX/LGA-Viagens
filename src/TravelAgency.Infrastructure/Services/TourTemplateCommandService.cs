using Microsoft.EntityFrameworkCore;
using TravelAgency.Application.Features.TourTemplates;
using TravelAgency.Domain.Common;
using TravelAgency.Domain.Entities;
using TravelAgency.Infrastructure.Persistence;

namespace TravelAgency.Infrastructure.Services;

public sealed class TourTemplateCommandService(AppDbContext dbContext) : ITourTemplateCommandService
{
    public async Task<Guid> CreateAsync(
        TourTemplateCreateDto dto,
        CancellationToken cancellationToken = default)
    {
        var template = TourTemplate.Create(
            dto.Title,
            dto.Description,
            dto.Type,
            dto.WhatToBring,
            dto.MeetingPoint,
            dto.Duration,
            dto.Difficulty,
            dto.ImagesJson,
            dto.DefaultPrice,
            dto.Currency,
            dto.SortOrder);

        dbContext.TourTemplates.Add(template);
        await dbContext.SaveChangesAsync(cancellationToken);

        return template.Id;
    }

    public async Task UpdateAsync(
        Guid id,
        TourTemplateUpdateDto dto,
        CancellationToken cancellationToken = default)
    {
        var template = await dbContext.TourTemplates
            .FirstOrDefaultAsync(x => x.Id == id && !x.IsDeleted, cancellationToken);

        if (template is null)
            throw new DomainException("Modelo de passeio não encontrado.");

        template.Update(
            dto.Title,
            dto.Description,
            dto.Type,
            dto.WhatToBring,
            dto.MeetingPoint,
            dto.Duration,
            dto.Difficulty,
            dto.ImagesJson,
            dto.DefaultPrice,
            dto.Currency,
            dto.SortOrder,
            dto.IsActive);

        await dbContext.SaveChangesAsync(cancellationToken);
    }

    public async Task DeleteAsync(
        Guid id,
        CancellationToken cancellationToken = default)
    {
        var template = await dbContext.TourTemplates
            .FirstOrDefaultAsync(x => x.Id == id && !x.IsDeleted, cancellationToken);

        if (template is null)
            throw new DomainException("Modelo de passeio não encontrado.");

        template.SoftDelete();
        await dbContext.SaveChangesAsync(cancellationToken);
    }

    public async Task ActivateAsync(
        Guid id,
        CancellationToken cancellationToken = default)
    {
        var template = await dbContext.TourTemplates
            .FirstOrDefaultAsync(x => x.Id == id && !x.IsDeleted, cancellationToken);

        if (template is null)
            throw new DomainException("Modelo de passeio não encontrado.");

        template.Activate();
        await dbContext.SaveChangesAsync(cancellationToken);
    }

    public async Task DeactivateAsync(
        Guid id,
        CancellationToken cancellationToken = default)
    {
        var template = await dbContext.TourTemplates
            .FirstOrDefaultAsync(x => x.Id == id && !x.IsDeleted, cancellationToken);

        if (template is null)
            throw new DomainException("Modelo de passeio não encontrado.");

        template.Deactivate();
        await dbContext.SaveChangesAsync(cancellationToken);
    }
}