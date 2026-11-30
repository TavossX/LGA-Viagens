using Microsoft.EntityFrameworkCore;
using TravelAgency.Application.Features.Customer;
using TravelAgency.Domain.Entities;
using TravelAgency.Domain.Enums;
using TravelAgency.Infrastructure.Persistence;

namespace TravelAgency.Infrastructure.Services;

public sealed class CustomerReservationService(AppDbContext dbContext) : ICustomerReservationService
{
    public async Task<IReadOnlyCollection<CustomerReservationSummaryDto>> GetReservationsAsync(
        Guid customerId,
        CancellationToken cancellationToken = default)
    {
        var reservations = await dbContext.Reservations
            .AsNoTracking()
            .Where(x => x.CustomerId == customerId)
            .Select(x => new CustomerReservationSummaryDto(
                x.Id,
                x.Code,
                x.TravelPackageId,
                x.TravelPackage.Title,
                x.TravelPackage.Destination,
                x.TravelPackage.Country,
                x.TravelStartDate,
                x.TravelEndDate,
                x.Status,
                x.PaymentStatus,
                x.TotalAmount,
                x.DiscountAmount,
                x.Currency,
                x.TravelersCount,
                x.Vouchers.Count(v => v.Status == VoucherStatus.Active),
                x.TravelPackage.CoverImageUrl,
                x.ReservationDate,
                x.ConfirmedAt))
            .ToListAsync(cancellationToken);

        var today = DateOnly.FromDateTime(DateTime.UtcNow);

        var upcoming = reservations
            .Where(x => x.TravelStartDate >= today)
            .OrderBy(x => x.TravelStartDate)
            .ThenBy(x => x.PackageTitle);

        var history = reservations
            .Where(x => x.TravelStartDate < today)
            .OrderByDescending(x => x.TravelStartDate)
            .ThenBy(x => x.PackageTitle);

        return upcoming.Concat(history).ToList();
    }

    public async Task<CustomerReservationDetailsDto?> GetReservationAsync(
        Guid customerId,
        Guid reservationId,
        CancellationToken cancellationToken = default)
    {
        var reservation = await dbContext.Reservations
            .AsNoTracking()
            .Include(x => x.TravelPackage)
            .Include(x => x.Travelers)
            .Include(x => x.Items)
            .Include(x => x.Vouchers)
                .ThenInclude(x => x.ReservationItem)
            .Include(x => x.UsefulContacts)
            .FirstOrDefaultAsync(
                x => x.Id == reservationId && x.CustomerId == customerId,
                cancellationToken);

        if (reservation is null)
            return null;

        return new CustomerReservationDetailsDto(
            reservation.Id,
            reservation.Code,
            reservation.TravelPackageId,
            reservation.TravelPackage.Title,
            reservation.TravelPackage.Description,
            reservation.TravelPackage.Destination,
            reservation.TravelPackage.Country,
            reservation.TravelStartDate,
            reservation.TravelEndDate,
            reservation.Status,
            reservation.PaymentStatus,
            reservation.TotalAmount,
            reservation.DiscountAmount,
            reservation.Currency,
            reservation.TravelersCount,
            reservation.Notes,
            reservation.CancellationReason,
            reservation.ReservationDate,
            reservation.ConfirmedAt,
            reservation.CancelledAt,
            reservation.TravelPackage.CoverImageUrl,
            MapTravelers(reservation.Travelers),
            MapItems(reservation.Items),
            MapVouchers(reservation.Vouchers),
            MapUsefulContacts(reservation.UsefulContacts));
    }

    public async Task<CustomerVoucherDetailsDto?> GetVoucherAsync(
        Guid customerId,
        Guid voucherId,
        CancellationToken cancellationToken = default)
    {
        var voucher = await dbContext.Vouchers
            .AsNoTracking()
            .Include(x => x.Reservation)
            .Include(x => x.ReservationItem)
            .FirstOrDefaultAsync(
                x => x.Id == voucherId && x.Reservation.CustomerId == customerId,
                cancellationToken);

        if (voucher is null)
            return null;

        return new CustomerVoucherDetailsDto(
            voucher.Id,
            voucher.ReservationId,
            voucher.ReservationItemId,
            voucher.Reservation.Code,
            voucher.Code,
            voucher.Type,
            voucher.Status,
            voucher.QrPayload,
            voucher.ValidFrom,
            voucher.ValidUntil,
            voucher.IssuedAt,
            voucher.UsedAt,
            voucher.ReservationItem?.SupplierName,
            voucher.ReservationItem?.Location,
            voucher.ReservationItem?.Title,
            voucher.SnapshotJson,
            BuildInstructions(voucher.Type, voucher.ReservationItem));
    }

    private static IReadOnlyCollection<CustomerTravelerDto> MapTravelers(
        IEnumerable<Traveler> travelers)
    {
        return travelers
            .OrderByDescending(x => x.IsPrimary)
            .ThenBy(x => x.FullName)
            .Select(x => new CustomerTravelerDto(
                x.Id,
                x.FullName,
                x.Type,
                x.IsPrimary,
                x.Document,
                x.DocumentType))
            .ToList();
    }

    private static IReadOnlyCollection<CustomerReservationItemDto> MapItems(
        IEnumerable<ReservationItem> items)
    {
        return items
            .OrderBy(x => x.StartAt ?? DateTimeOffset.MaxValue)
            .ThenBy(x => x.SortOrder)
            .ThenBy(x => x.Title)
            .Select(x => new CustomerReservationItemDto(
                x.Id,
                x.Type,
                x.Title,
                x.Description,
                x.StartAt,
                x.EndAt,
                x.Location,
                x.SupplierName,
                x.ConfirmationCode,
                x.Notes,
                x.DetailsJson,
                x.SortOrder,
                x.Currency,
                x.UnitPrice,
                x.Quantity,
                x.TotalAmount,
                x.IsVisibleToClient,
                x.VoucherStorageKey,
                x.VoucherFileName))
            .ToList();
    }

    private static IReadOnlyCollection<CustomerUsefulContactDto> MapUsefulContacts(
        IEnumerable<UsefulContact> contacts)
    {
        return contacts
            .Where(x => x.IsVisibleToClient)
            .OrderBy(x => x.SortOrder)
            .ThenBy(x => x.Name)
            .Select(x => new CustomerUsefulContactDto(
                x.Id,
                x.Name,
                x.Role,
                x.Phone,
                x.Email,
                x.WhatsApp,
                x.Notes,
                x.Type,
                x.SortOrder,
                x.IsVisibleToClient))
            .ToList();
    }

    private static IReadOnlyCollection<CustomerVoucherDto> MapVouchers(
        IEnumerable<Voucher> vouchers)
    {
        return vouchers
            .OrderBy(x => x.ValidFrom)
            .ThenBy(x => x.Code)
            .Select(x => new CustomerVoucherDto(
                x.Id,
                x.ReservationItemId,
                x.Code,
                x.Type,
                x.Status,
                x.QrPayload,
                x.ValidFrom,
                x.ValidUntil,
                x.IssuedAt,
                x.UsedAt,
                x.ReservationItem?.SupplierName,
                x.ReservationItem?.Location,
                x.ReservationItem?.Title))
            .ToList();
    }

    private static string BuildInstructions(VoucherType type, ReservationItem? item)
    {
        var reference = string.IsNullOrWhiteSpace(item?.Title)
            ? "no local do serviço"
            : $"em {item.Title}";

        return type switch
        {
            VoucherType.Hotel =>
                $"Apresente este voucher na recepção do hotel {reference}, junto com um documento de identificação com foto.",
            VoucherType.Transfer =>
                $"Apresente este voucher ao motorista {reference} no horário informado. Tenha o documento de identificação em mãos.",
            VoucherType.Tour =>
                $"Apresente este voucher ao guia {reference} no ponto de encontro combinado, com pelo menos 15 minutos de antecedência.",
            VoucherType.Flight =>
                $"Apresente este voucher no balcão da companhia aérea {reference} e mantenha o documento de identificação em mãos.",
            VoucherType.Insurance =>
                "Em caso de sinistro, entre em contato com a central de atendimento do seguro informada no voucher e tenha este código disponível.",
            _ =>
                $"Apresente este voucher {reference} no momento da utilização do serviço."
        };
    }
}
