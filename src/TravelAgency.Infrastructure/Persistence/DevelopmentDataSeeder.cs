using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;
using TravelAgency.Application.Common.Security;
using TravelAgency.Domain.Entities;
using TravelAgency.Domain.Enums;

namespace TravelAgency.Infrastructure.Persistence;

public sealed class DevelopmentDataSeeder(
    AppDbContext dbContext,
    IPasswordHasherService passwordHasher,
    IConfiguration configuration,
    ILogger<DevelopmentDataSeeder> logger)
{
    public async Task SeedAsync(CancellationToken cancellationToken = default)
    {
        var owner = await SeedOwnerAsync(cancellationToken);

        if (string.Equals(configuration["DevelopmentSeed:IncludeDemoData"], "false", StringComparison.OrdinalIgnoreCase))
            return;

        var customerName = configuration["DevelopmentSeed:CustomerName"] ?? "Cliente Demonstração";
        var customerEmail = configuration["DevelopmentSeed:CustomerEmail"] ?? "cliente@lga-viagens.local";
        var customerPassword = configuration["DevelopmentSeed:CustomerPassword"] ?? "Cliente@123456";

        if (await dbContext.CustomerAccounts.AnyAsync(x => x.Email == customerEmail, cancellationToken))
            return;

        var customer = Customer.Create(
            customerName,
            customerEmail,
            "+55 11 99999-0000",
            "12345678901",
            DocumentType.Cpf,
            new DateOnly(1990, 5, 12));

        var account = CustomerAccount.Create(
            customer.Id,
            customerEmail,
            passwordHasher.Hash(customerPassword),
            customer.Phone);

        dbContext.Customers.Add(customer);
        dbContext.CustomerAccounts.Add(account);

        var hotelSupplier = Supplier.Create(
            "Lisboa Premium Hotéis LTDA",
            "Hotel Avenida Palace",
            SupplierType.Hotel,
            "50.123.456/0001-10",
            DocumentType.Cnpj,
            "reservas@avenidapalace.example",
            "+351 21 321 8100",
            "Recepção",
            "https://www.avenidapalace.example");

        var transferSupplier = Supplier.Create(
            "Lisboa Transfers Turismo LTDA",
            "Lisboa Transfers",
            SupplierType.Transfer,
            "50.987.654/0001-20",
            DocumentType.Cnpj,
            "operacoes@lisboatransfers.example",
            "+351 21 555 0100",
            "Central de Operações",
            "https://www.lisboatransfers.example");

        var tourSupplier = Supplier.Create(
            "Belém Cultural Turismo LTDA",
            "Belém Cultural Tours",
            SupplierType.Tour,
            "50.222.333/0001-30",
            DocumentType.Cnpj,
            "guias@belemcultural.example",
            "+351 21 777 0200",
            "Equipe de Guias",
            "https://www.belemcultural.example");

        dbContext.Suppliers.AddRange(hotelSupplier, transferSupplier, tourSupplier);

        var travelStart = DateOnly.FromDateTime(DateTime.UtcNow).AddDays(21);
        var travelEnd = travelStart.AddDays(6);

        var travelPackage = TravelPackage.Create(
            "PKG-LIS-001",
            "Lisboa Encantadora — 7 dias",
            "lisboa-encantadora-7-dias",
            "Lisboa",
            "Portugal",
            travelStart,
            travelEnd,
            8900m,
            24,
            "Sete dias para descobrir a história, a gastronomia e os mirantes de Lisboa, com hospedagem central, transfers privativos e passeio guiado por Belém.",
            "BRL",
            null,
            "{\"highlights\":[\"Hotel no centro histórico\",\"Transfer privativo\",\"Tour guiado em Belém\"]}");

        var hotelStart = AtLisbon(travelStart, 15, 0);
        var hotelEnd = AtLisbon(travelEnd, 11, 0);
        var transferStart = AtLisbon(travelStart, 10, 0);
        var transferEnd = AtLisbon(travelStart, 12, 0);
        var tourStart = AtLisbon(travelStart.AddDays(2), 9, 0);
        var tourEnd = AtLisbon(travelStart.AddDays(2), 17, 0);

        var hotelItem = PackageItem.Create(
            travelPackage.Id,
            ItemType.Hotel,
            "Hospedagem no Hotel Avenida Palace",
            1,
            hotelStart,
            hotelEnd,
            "Quarto duplo superior com café da manhã incluso. Check-in a partir das 15h e check-out até as 11h.",
            "Rua 1º de Dezembro, 123 — Baixa, Lisboa",
            hotelSupplier.Id,
            "HTL-LIS-8801",
            3200m,
            "BRL",
            true,
            "{\"room\":\"Duplo Superior\",\"mealPlan\":\"Café da manhã incluso\",\"checkIn\":\"15:00\",\"checkOut\":\"11:00\"}");

        var transferItem = PackageItem.Create(
            travelPackage.Id,
            ItemType.Transfer,
            "Transfer privativo Aeroporto de Lisboa → Hotel",
            2,
            transferStart,
            transferEnd,
            "Transfer privativo com motorista bilíngue. O motorista aguarda no desembarque com placa de identificação.",
            "Aeroporto Humberto Delgado — Lisboa",
            transferSupplier.Id,
            "TRF-LIS-4410",
            700m,
            "BRL",
            true,
            "{\"meetingPoint\":\"Desembarque do Aeroporto de Lisboa\",\"vehicle\":\"Sedan executivo\",\"passengers\":2}");

        var tourItem = PackageItem.Create(
            travelPackage.Id,
            ItemType.Tour,
            "Passeio guiado por Belém e Mosteiro dos Jerónimos",
            3,
            tourStart,
            tourEnd,
            "Tour guiado de dia inteiro com ingressos para o Mosteiro dos Jerónimos e Torre de Belém, além de degustação do pastel de Belém.",
            "Praça do Império — Belém, Lisboa",
            tourSupplier.Id,
            "TUR-LIS-7720",
            450m,
            "BRL",
            true,
            "{\"guide\":\"João Martins\",\"languages\":[\"Português\",\"Inglês\"],\"includes\":[\"Ingressos\",\"Degustação do pastel de Belém\"]}");

        travelPackage.AddItem(hotelItem);
        travelPackage.AddItem(transferItem);
        travelPackage.AddItem(tourItem);
        travelPackage.Publish();

        dbContext.TravelPackages.Add(travelPackage);
        dbContext.PackageItems.AddRange(hotelItem, transferItem, tourItem);

        await dbContext.SaveChangesAsync(cancellationToken);

        var packageItems = await dbContext.PackageItems
            .Include(x => x.Supplier)
            .Where(x => x.TravelPackageId == travelPackage.Id)
            .OrderBy(x => x.SortOrder)
            .ToListAsync(cancellationToken);

        var reservation = Reservation.Create(
            customer.Id,
            travelPackage.Id,
            owner.Id,
            travelStart,
            travelEnd,
            "BRL",
            ReservationSource.Mobile,
            "Reserva criada automaticamente para demonstração do aplicativo mobile.");

        reservation.AddTraveler(Traveler.Create(
            reservation.Id,
            customer.FullName,
            TravelerType.Adult,
            customer.Document,
            DocumentType.Cpf,
            customer.BirthDate,
            customer.Email,
            customer.Phone,
            null,
            true));

        reservation.AddTraveler(Traveler.Create(
            reservation.Id,
            "Mariana Almeida",
            TravelerType.Adult,
            "98765432100",
            DocumentType.Cpf,
            new DateOnly(1992, 8, 23),
            "mariana.almeida@example.com",
            "+55 11 98888-1111",
            "Prefere assento na janela.",
            false));

        var reservationItems = new List<ReservationItem>();

        foreach (var packageItem in packageItems)
        {
            var reservationItem = ReservationItem.CreateFromPackageItem(reservation.Id, packageItem);
            reservation.AddItem(reservationItem);
            reservationItems.Add(reservationItem);
        }

        reservation.UpdatePaymentStatus(PaymentStatus.Paid);
        reservation.Confirm();

        foreach (var reservationItem in reservationItems)
        {
            var voucherType = MapVoucherType(reservationItem.Type);
            var validFrom = reservationItem.StartAt ?? hotelStart;
            var validUntil = reservationItem.EndAt ?? hotelEnd;
            var voucherCode = $"VCH-{voucherType.ToString().ToUpperInvariant()}-{reservationItems.IndexOf(reservationItem) + 1:0000}";

            var snapshotJson = JsonSerializer.Serialize(new
            {
                reservation = reservation.Code,
                item = reservationItem.Title,
                type = reservationItem.Type.ToString(),
                supplier = reservationItem.SupplierName,
                location = reservationItem.Location,
                startAt = reservationItem.StartAt,
                endAt = reservationItem.EndAt,
                details = reservationItem.DetailsJson,
                traveler = customer.FullName
            });

            var qrPayload = JsonSerializer.Serialize(new
            {
                code = voucherCode,
                type = voucherType.ToString(),
                reservation = reservation.Code,
                validFrom,
                validUntil
            });

            var voucher = Voucher.Issue(
                reservation.Id,
                voucherType,
                voucherCode,
                qrPayload,
                validFrom,
                validUntil,
                snapshotJson,
                reservationItem.Id);

            reservation.AddVoucher(voucher);

            dbContext.ReservationItems.Add(reservationItem);
            dbContext.Vouchers.Add(voucher);
        }

        dbContext.Reservations.Add(reservation);
        dbContext.ClientTravelAccesses.Add(
            ClientTravelAccess.Create(customer.Id, travelPackage.Id, owner.Id, reservation.Id));

        await dbContext.SaveChangesAsync(cancellationToken);

        logger.LogInformation(
            "Cliente de desenvolvimento criado: {Email} (reserva {ReservationCode})",
            customerEmail,
            reservation.Code);
    }

    private async Task<User> SeedOwnerAsync(CancellationToken cancellationToken)
    {
        var name = configuration["DevelopmentSeed:StaffName"] ?? "Owner LGA";
        var email = configuration["DevelopmentSeed:StaffEmail"] ?? "owner@lga-viagens.local";
        var password = configuration["DevelopmentSeed:StaffPassword"] ?? "Owner@123456";

        var owner = await dbContext.Users.FirstOrDefaultAsync(x => x.Email == email, cancellationToken);

        if (owner is not null)
            return owner;

        owner = User.Create(name, email, passwordHasher.Hash(password), UserRole.Owner);

        dbContext.Users.Add(owner);
        await dbContext.SaveChangesAsync(cancellationToken);

        logger.LogInformation("Usuário Owner de desenvolvimento criado: {Email}", owner.Email);

        return owner;
    }

    private static DateTimeOffset AtLisbon(DateOnly date, int hour, int minute)
    {
        return new DateTimeOffset(
            date.ToDateTime(new TimeOnly(hour, minute)),
            TimeSpan.FromHours(1));
    }

    private static VoucherType MapVoucherType(ItemType type)
    {
        return type switch
        {
            ItemType.Hotel => VoucherType.Hotel,
            ItemType.Transfer => VoucherType.Transfer,
            ItemType.Tour => VoucherType.Tour,
            ItemType.Flight => VoucherType.Flight,
            ItemType.Insurance => VoucherType.Insurance,
            _ => VoucherType.General
        };
    }
}
