using TravelAgency.Application.Common.Models;

namespace TravelAgency.Application.Features.UsefulContacts;

public interface IUsefulContactService
{
    Task<IReadOnlyCollection<UsefulContactDto>> GetByReservationAsync(
        Guid reservationId,
        CancellationToken cancellationToken = default);

    Task<UsefulContactDto?> GetByIdAsync(
        Guid id,
        CancellationToken cancellationToken = default);

    Task<Guid> CreateAsync(
        UsefulContactCreateDto dto,
        CancellationToken cancellationToken = default);

    Task UpdateAsync(
        Guid id,
        UsefulContactUpdateDto dto,
        CancellationToken cancellationToken = default);

    Task DeleteAsync(
        Guid id,
        CancellationToken cancellationToken = default);
}