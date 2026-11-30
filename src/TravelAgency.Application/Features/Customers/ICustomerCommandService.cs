using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.Customers;

public interface ICustomerCommandService
{
    Task<Guid> CreateAsync(
        CustomerCreateDto dto,
        CancellationToken cancellationToken = default);

    Task UpdateAsync(
        Guid id,
        CustomerUpdateDto dto,
        CancellationToken cancellationToken = default);

    Task ActivateAsync(
        Guid id,
        CancellationToken cancellationToken = default);

    Task DeactivateAsync(
        Guid id,
        CancellationToken cancellationToken = default);

    Task DeleteAsync(
        Guid id,
        CancellationToken cancellationToken = default);
}

public sealed record CustomerCreateDto(
    string FullName,
    string? Email,
    string? Phone,
    string? Document,
    DocumentType? DocumentType,
    DateOnly? BirthDate,
    string? Notes);

public sealed record CustomerUpdateDto(
    string FullName,
    string? Email,
    string? Phone,
    string? Document,
    DocumentType? DocumentType,
    DateOnly? BirthDate,
    string? Notes);