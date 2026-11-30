namespace TravelAgency.Application.Features.Customer;

public interface ICustomerReservationService
{
    Task<IReadOnlyCollection<CustomerReservationSummaryDto>> GetReservationsAsync(
        Guid customerId,
        CancellationToken cancellationToken = default);

    Task<CustomerReservationDetailsDto?> GetReservationAsync(
        Guid customerId,
        Guid reservationId,
        CancellationToken cancellationToken = default);

    Task<CustomerVoucherDetailsDto?> GetVoucherAsync(
        Guid customerId,
        Guid voucherId,
        CancellationToken cancellationToken = default);
}
