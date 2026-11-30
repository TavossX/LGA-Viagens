using Microsoft.EntityFrameworkCore;
using TravelAgency.Application.Common.Models;
using TravelAgency.Application.Features.TourTemplates;
using TravelAgency.Domain.Common;
using TravelAgency.Domain.Entities;
using TravelAgency.Infrastructure.Persistence;

namespace TravelAgency.Infrastructure.Services;

public sealed class TourTemplateService(AppDbContext dbContext) : ITourTemplateService
{
    private const int MaxPageSize = 100;

    public async Task<PagedResult<TourTemplateDto>> GetAllAsync(
        TourTemplateQuery query,
        CancellationToken cancellationToken = default)
    {
        var page = Math.Clamp(query.Page, 1, 100_000);
        var pageSize = Math.Clamp(query.PageSize, 1, MaxPageSize);

        IQueryable<TourTemplate> templates = dbContext.TourTemplates.AsNoTracking();

        if (!string.IsNullOrWhiteSpace(query.Search))
        {
            var term = query.Search.Trim();
            var pattern = $"%{term}%";

            templates = templates.Where(x =>
                EF.Functions.ILike(x.Title, pattern) ||
                (x.Description != null && EF.Functions.ILike(x.Description, pattern)));
        }

        if (query.Type.HasValue)
        {
            templates = templates.Where(x => x.Type == query.Type.Value);
        }

        if (query.IsActive.HasValue)
        {
            templates = templates.Where(x => x.IsActive == query.IsActive.Value);
        }

        var totalItems = await templates.CountAsync(cancellationToken);

        var items = await templates
            .OrderBy(x => x.SortOrder)
            .ThenBy(x => x.Title)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Select(x => new TourTemplateDto(
                x.Id,
                x.Title,
                x.Description,
                x.Type,
                x.WhatToBring,
                x.MeetingPoint,
                x.Duration,
                x.Difficulty,
                x.ImagesJson,
                x.DefaultPrice,
                x.Currency,
                x.SortOrder,
                x.IsActive))
            .ToListAsync(cancellationToken);

        return new PagedResult<TourTemplateDto>(items, page, pageSize, totalItems);
    }

    public async Task<TourTemplateDto?> GetByIdAsync(
        Guid id,
        CancellationToken cancellationToken = default)
    {
        var template = await dbContext.TourTemplates
            .AsNoTracking()
            .FirstOrDefaultAsync(x => x.Id == id, cancellationToken);

        if (template is null)
            return null;

        return new TourTemplateDto(
            template.Id,
            template.Title,
            template.Description,
            template.Type,
            template.WhatToBring,
            template.MeetingPoint,
            template.Duration,
            template.Difficulty,
            template.ImagesJson,
            template.DefaultPrice,
            template.Currency,
            template.SortOrder,
            template.IsActive);
    }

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
}