using Microsoft.EntityFrameworkCore;
using TravelAgency.Application.Features.UsefulContacts;
using TravelAgency.Domain.Common;
using TravelAgency.Domain.Entities;
using TravelAgency.Domain.Enums;
using TravelAgency.Infrastructure.Persistence;

namespace TravelAgency.Infrastructure.Services;

public sealed class UsefulContactService(AppDbContext dbContext) : IUsefulContactService
{
    public async Task<IReadOnlyCollection<UsefulContactDto>> GetByReservationAsync(
        Guid reservationId,
        CancellationToken cancellationToken = default)
    {
        var contacts = await dbContext.UsefulContacts
            .AsNoTracking()
            .Where(x => x.ReservationId == reservationId)
            .OrderBy(x => x.SortOrder)
            .ThenBy(x => x.Name)
            .Select(x => new UsefulContactDto(
                x.Id,
                x.ReservationId,
                x.Name,
                x.Role,
                x.Phone,
                x.Email,
                x.WhatsApp,
                x.Notes,
                x.Type,
                x.SortOrder,
                x.IsVisibleToClient))
            .ToListAsync(cancellationToken);

        return contacts;
    }

    public async Task<UsefulContactDto?> GetByIdAsync(
        Guid id,
        CancellationToken cancellationToken = default)
    {
        var contact = await dbContext.UsefulContacts
            .AsNoTracking()
            .FirstOrDefaultAsync(x => x.Id == id, cancellationToken);

        if (contact is null)
            return null;

        return new UsefulContactDto(
            contact.Id,
            contact.ReservationId,
            contact.Name,
            contact.Role,
            contact.Phone,
            contact.Email,
            contact.WhatsApp,
            contact.Notes,
            contact.Type,
            contact.SortOrder,
            contact.IsVisibleToClient);
    }

    public async Task<Guid> CreateAsync(
        UsefulContactCreateDto dto,
        CancellationToken cancellationToken = default)
    {
        var reservation = await dbContext.Reservations
            .FirstOrDefaultAsync(x => x.Id == dto.ReservationId && !x.IsDeleted, cancellationToken);

        if (reservation is null)
            throw new DomainException("Reserva não encontrada.");

        var contact = UsefulContact.Create(
            dto.ReservationId,
            dto.Name,
            dto.Type,
            dto.Role,
            dto.Phone,
            dto.Email,
            dto.WhatsApp,
            dto.Notes,
            dto.SortOrder,
            dto.IsVisibleToClient);

        dbContext.UsefulContacts.Add(contact);
        await dbContext.SaveChangesAsync(cancellationToken);

        return contact.Id;
    }

    public async Task UpdateAsync(
        Guid id,
        UsefulContactUpdateDto dto,
        CancellationToken cancellationToken = default)
    {
        var contact = await dbContext.UsefulContacts
            .FirstOrDefaultAsync(x => x.Id == id && !x.IsDeleted, cancellationToken);

        if (contact is null)
            throw new DomainException("Contato não encontrado.");

        contact.Update(
            dto.Name,
            dto.Type,
            dto.Role,
            dto.Phone,
            dto.Email,
            dto.WhatsApp,
            dto.Notes,
            dto.SortOrder,
            dto.IsVisibleToClient);

        await dbContext.SaveChangesAsync(cancellationToken);
    }

    public async Task DeleteAsync(
        Guid id,
        CancellationToken cancellationToken = default)
    {
        var contact = await dbContext.UsefulContacts
            .FirstOrDefaultAsync(x => x.Id == id && !x.IsDeleted, cancellationToken);

        if (contact is null)
            throw new DomainException("Contato não encontrado.");

        contact.SoftDelete();
        await dbContext.SaveChangesAsync(cancellationToken);
    }
}