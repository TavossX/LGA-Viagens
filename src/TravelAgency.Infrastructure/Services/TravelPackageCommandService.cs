using Microsoft.EntityFrameworkCore;
using TravelAgency.Application.Features.TravelPackages;
using TravelAgency.Domain.Common;
using TravelAgency.Domain.Entities;
using TravelAgency.Domain.Enums;
using TravelAgency.Infrastructure.Persistence;

namespace TravelAgency.Infrastructure.Services;

public sealed class TravelPackageCommandService(AppDbContext dbContext) : ITravelPackageCommandService
{
    public async Task<Guid> CreateAsync(
        TravelPackageCreateDto dto,
        CancellationToken cancellationToken = default)
    {
        Validate(dto);

        var travelPackage = TravelPackage.Create(
            dto.Code,
            dto.Title,
            dto.Slug,
            dto.Destination,
            dto.Country,
            dto.StartDate,
            dto.EndDate,
            dto.BasePrice,
            dto.Capacity,
            dto.Description,
            dto.Currency,
            dto.CoverImageUrl,
            dto.MetadataJson);

        foreach (var itemDto in dto.Items)
        {
            travelPackage.AddItem(CreateItem(travelPackage.Id, itemDto));
        }

        travelPackage.ChangeStatus(dto.Status);

        dbContext.TravelPackages.Add(travelPackage);
        await dbContext.SaveChangesAsync(cancellationToken);

        return travelPackage.Id;
    }

    public async Task UpdateAsync(
        Guid id,
        TravelPackageCreateDto dto,
        CancellationToken cancellationToken = default)
    {
        Validate(dto);

        var travelPackage = await dbContext.TravelPackages
            .Include(tp => tp.Items)
            .FirstOrDefaultAsync(tp => tp.Id == id && !tp.IsDeleted, cancellationToken);

        if (travelPackage is null)
            throw new DomainException("Pacote não encontrado.");

        travelPackage.Update(
            dto.Title,
            dto.Slug,
            dto.Description ?? string.Empty,
            dto.Destination,
            dto.Country,
            dto.StartDate,
            dto.EndDate,
            dto.BasePrice,
            dto.Capacity,
            dto.Currency,
            dto.CoverImageUrl,
            dto.MetadataJson);

        var existingItems = travelPackage.Items.ToDictionary(item => item.Id);

foreach (var incoming in dto.Items)
            {
                if (incoming.Id.HasValue && existingItems.Remove(incoming.Id.Value, out var existing))
                {
                    existing.Update(
                        incoming.Type,
                        incoming.Title,
                        incoming.Description,
                        incoming.StartAt,
                        incoming.EndAt,
                        incoming.Location,
                        incoming.SupplierId,
                        incoming.ConfirmationCode,
                        incoming.SortOrder,
                        incoming.Price,
                        incoming.Currency,
                        incoming.IsIncluded,
                        incoming.DetailsJson,
                        incoming.IsVisibleToClient,
                        incoming.VoucherStorageKey,
                        incoming.VoucherFileName);
                }
                else
                {
                    travelPackage.AddItem(CreateItem(travelPackage.Id, incoming));
                }
            }

        foreach (var removed in existingItems.Values)
        {
            travelPackage.RemoveItem(removed);
            dbContext.PackageItems.Remove(removed);
        }

        travelPackage.ChangeStatus(dto.Status);

        await dbContext.SaveChangesAsync(cancellationToken);
    }

    public async Task DeleteAsync(
        Guid id,
        CancellationToken cancellationToken = default)
    {
        var travelPackage = await dbContext.TravelPackages
            .FirstOrDefaultAsync(tp => tp.Id == id && !tp.IsDeleted, cancellationToken);

        if (travelPackage is null)
            throw new DomainException("Pacote não encontrado.");

        travelPackage.SoftDelete();
        await dbContext.SaveChangesAsync(cancellationToken);
    }

    public async Task ChangeStatusAsync(
        Guid id,
        PackageStatus status,
        CancellationToken cancellationToken = default)
    {
        var travelPackage = await dbContext.TravelPackages
            .Include(tp => tp.Items)
            .FirstOrDefaultAsync(tp => tp.Id == id && !tp.IsDeleted, cancellationToken);

        if (travelPackage is null)
            throw new DomainException("Pacote não encontrado.");

        travelPackage.ChangeStatus(status);
        await dbContext.SaveChangesAsync(cancellationToken);
    }

    public async Task<Guid> DuplicateAsync(
        Guid id,
        string newCode,
        string newTitle,
        DateOnly newStartDate,
        DateOnly newEndDate,
        CancellationToken cancellationToken = default)
    {
        var sourcePackage = await dbContext.TravelPackages
            .Include(tp => tp.Items)
            .FirstOrDefaultAsync(tp => tp.Id == id && !tp.IsDeleted, cancellationToken);

        if (sourcePackage is null)
            throw new DomainException("Pacote não encontrado.");

        if (string.IsNullOrWhiteSpace(newCode))
            throw new DomainException("O código do novo pacote é obrigatório.");

        if (string.IsNullOrWhiteSpace(newTitle))
            throw new DomainException("O título do novo pacote é obrigatório.");

        if (newEndDate < newStartDate)
            throw new DomainException("A data final do pacote não pode ser anterior à data inicial.");

        var slug = newTitle.Trim().ToLowerInvariant()
            .Replace(" ", "-")
            .Replace("ç", "c")
            .Replace("ã", "a")
            .Replace("õ", "o")
            .Replace("á", "a")
            .Replace("é", "e")
            .Replace("í", "i")
            .Replace("ó", "o")
            .Replace("ú", "u")
            .Replace("à", "a")
            .Replace("ê", "e")
            .Replace("ô", "o");

        var travelPackage = TravelPackage.Create(
            newCode.Trim().ToUpperInvariant(),
            newTitle.Trim(),
            slug,
            sourcePackage.Destination,
            sourcePackage.Country,
            newStartDate,
            newEndDate,
            sourcePackage.BasePrice,
            sourcePackage.Capacity,
            sourcePackage.Description,
            sourcePackage.Currency,
            sourcePackage.CoverImageUrl,
            sourcePackage.MetadataJson);

        foreach (var item in sourcePackage.Items)
        {
            travelPackage.AddItem(PackageItem.Create(
                travelPackage.Id,
                item.Type,
                item.Title,
                item.SortOrder,
                item.StartAt,
                item.EndAt,
                item.Description,
                item.Location,
                item.SupplierId,
                item.ConfirmationCode,
                item.Price,
                item.Currency,
                item.IsIncluded,
                item.DetailsJson,
                item.IsVisibleToClient,
                item.VoucherStorageKey,
                item.VoucherFileName));
        }

        travelPackage.ChangeStatus(PackageStatus.Draft);

        dbContext.TravelPackages.Add(travelPackage);
        await dbContext.SaveChangesAsync(cancellationToken);

        return travelPackage.Id;
    }

    private static PackageItem CreateItem(Guid travelPackageId, PackageItemCreateDto dto)
    {
        return PackageItem.Create(
            travelPackageId,
            dto.Type,
            dto.Title,
            dto.SortOrder,
            dto.StartAt,
            dto.EndAt,
            dto.Description,
            dto.Location,
            dto.SupplierId,
            dto.ConfirmationCode,
            dto.Price,
            dto.Currency,
            dto.IsIncluded,
            dto.DetailsJson,
            dto.IsVisibleToClient,
            dto.VoucherStorageKey,
            dto.VoucherFileName);
    }

    private static void Validate(TravelPackageCreateDto dto)
    {
        dto.Items ??= [];

        if (string.IsNullOrWhiteSpace(dto.Code))
            throw new DomainException("O código do pacote é obrigatório.");

        if (string.IsNullOrWhiteSpace(dto.Title))
            throw new DomainException("O título do pacote é obrigatório.");

        if (string.IsNullOrWhiteSpace(dto.Slug))
            throw new DomainException("O slug do pacote é obrigatório.");

        if (string.IsNullOrWhiteSpace(dto.Destination))
            throw new DomainException("O destino do pacote é obrigatório.");

        if (string.IsNullOrWhiteSpace(dto.Country))
            throw new DomainException("O país do pacote é obrigatório.");

        if (dto.EndDate < dto.StartDate)
            throw new DomainException("A data final do pacote não pode ser anterior à data inicial.");

        if (dto.BasePrice < 0)
            throw new DomainException("O preço base do pacote não pode ser negativo.");

        if (dto.Capacity <= 0)
            throw new DomainException("A capacidade do pacote deve ser maior que zero.");

        if (dto.Items.Count == 0)
            throw new DomainException("O pacote deve ter pelo menos um item.");
    }
}
