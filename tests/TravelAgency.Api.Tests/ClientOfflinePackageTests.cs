using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging.Abstractions;
using TravelAgency.Domain.Entities;
using TravelAgency.Domain.Enums;
using TravelAgency.Infrastructure.Persistence;
using TravelAgency.Infrastructure.Security;
using TravelAgency.Infrastructure.Services;

namespace TravelAgency.Api.Tests;

public sealed class ClientOfflinePackageTests
{
    [Fact]
    public async Task PublishedFull_ReturnsOnlyOwnVouchersContactsAndSyncChanges()
    {
        await using var context = CreateContext();
        var scenario = await SeedAsync(context);
        var service = CreateService(context);

        var full = await service.GetPublishedFullAsync(scenario.Package.Id, scenario.CustomerA.Id);

        Assert.NotNull(full);
        var item = Assert.Single(full.Items);
        Assert.Equal("Passeio visível", item.Title);
        Assert.Empty(full.Documents);
        Assert.Empty(full.ImageUrls);

        var voucher = Assert.Single(full.Vouchers);
        Assert.Equal("VCH-A", voucher.Code);
        Assert.Equal(item.Id, voucher.PackageItemId);
        Assert.Equal("Contato A", Assert.Single(full.Contacts).Name);

        var upToDate = await service.GetSyncStatusAsync(
            scenario.Package.Id,
            scenario.CustomerA.Id,
            full.SyncMeta.ETag);

        Assert.NotNull(upToDate);
        Assert.False(upToDate.HasUpdates);
        Assert.Equal(full.SyncMeta.ETag, upToDate.ETag);
        Assert.Equal(full.SyncMeta.Version, upToDate.ServerVersion);

        await Task.Delay(20);
        scenario.VisibleItem.AttachVoucher("vouchers/hotel-v2.pdf", "hotel-v2.pdf");
        await context.SaveChangesAsync();

        var updated = await service.GetSyncStatusAsync(
            scenario.Package.Id,
            scenario.CustomerA.Id,
            full.SyncMeta.ETag);

        Assert.NotNull(updated);
        Assert.True(updated.HasUpdates);
        Assert.NotEqual(full.SyncMeta.ETag, updated.ETag);
    }

    [Fact]
    public async Task DownloadUrls_UsesVoucherStorageKeyAndSkipsHiddenItems()
    {
        await using var context = CreateContext();
        var scenario = await SeedAsync(context);
        var service = CreateService(
            context,
            supabaseUrl: "https://demo.supabase.co",
            supabaseBucket: "media");

        var urls = await service.GetDownloadUrlsAsync(scenario.Package.Id, scenario.CustomerA.Id);

        Assert.NotNull(urls);
        Assert.Equal(
            "https://demo.supabase.co/storage/v1/object/public/media/packages/cover.jpg",
            urls.PackageCoverUrl);

        var download = Assert.Single(urls.Items);
        Assert.Equal(scenario.VisibleItem.Id, download.PackageItemId);
        Assert.Equal("", download.ImageUrl);
        Assert.Equal(
            "https://demo.supabase.co/storage/v1/object/public/media/vouchers/hotel-v1.pdf",
            download.VoucherPdfUrl);
        Assert.Null(download.DocumentUrl);
        Assert.Empty(urls.DocumentUrls);
    }

    [Fact]
    public async Task SyncStatus_CapsOfflineExpiryAt30DaysWhenAccessHasNoExpiry()
    {
        await using var context = CreateContext();
        var scenario = await SeedAsync(context);
        var service = CreateService(context);
        var now = DateTimeOffset.UtcNow;

        var status = await service.GetSyncStatusAsync(scenario.Package.Id, scenario.CustomerA.Id);

        Assert.NotNull(status);
        Assert.NotNull(status.ExpiresAt);
        Assert.InRange(status.ExpiresAt.Value, now.AddDays(29), now.AddDays(31));

        var full = await service.GetPublishedFullAsync(scenario.Package.Id, scenario.CustomerA.Id);
        Assert.NotNull(full);
        Assert.NotNull(full.SyncMeta.ExpiresAt);
    }

    [Fact]
    public async Task ExpiredOrRevokedAccess_IsDeniedAndExpiredIsListedAsExpired()
    {
        await using var context = CreateContext();
        var scenario = await SeedAsync(context);

        var customerC = Customer.Create("Cliente C", "c@test.local");
        context.Customers.Add(customerC);
        context.ClientTravelAccesses.Add(ClientTravelAccess.Create(
            customerC.Id,
            scenario.Package.Id,
            (await context.Users.SingleAsync()).Id,
            expiresAt: DateTimeOffset.UtcNow.AddMinutes(-5)));
        await context.SaveChangesAsync();

        var service = CreateService(context);
        var accessService = new ClientTravelAccessService(context);

        var listed = await accessService.GetByPackageAsync(scenario.Package.Id);
        var expired = Assert.Single(listed, x => x.CustomerId == customerC.Id);
        Assert.Equal(ClientAccessStatus.Expired, expired.Status);
        Assert.False(expired.IsAccessible);

        Assert.Null(await service.GetPublishedFullAsync(scenario.Package.Id, customerC.Id));
        Assert.Null(await service.GetSyncStatusAsync(scenario.Package.Id, customerC.Id));

        var accessA = await context.ClientTravelAccesses
            .SingleAsync(x => x.CustomerId == scenario.CustomerA.Id && x.TravelPackageId == scenario.Package.Id);
        accessA.Revoke();
        await context.SaveChangesAsync();

        Assert.Null(await service.GetPublishedFullAsync(scenario.Package.Id, scenario.CustomerA.Id));
        Assert.Null(await service.GetSyncStatusAsync(scenario.Package.Id, scenario.CustomerA.Id));
    }

    [Fact]
    public async Task DevelopmentDataSeeder_CreatesAccessForDemoCustomer()
    {
        await using var context = CreateContext();
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string?>
            {
                ["DevelopmentSeed:IncludeDemoData"] = "true"
            })
            .Build();
        var seeder = new DevelopmentDataSeeder(
            context,
            new PasswordHasherService(),
            configuration,
            NullLogger<DevelopmentDataSeeder>.Instance);

        await seeder.SeedAsync();

        var account = await context.CustomerAccounts
            .SingleAsync(x => x.Email == "cliente@lga-viagens.local");
        var reservation = await context.Reservations
            .SingleAsync(x => x.CustomerId == account.CustomerId);
        var access = await context.ClientTravelAccesses
            .SingleAsync(x => x.CustomerId == account.CustomerId);

        Assert.True(access.IsAccessible());
        Assert.Equal(reservation.TravelPackageId, access.TravelPackageId);
        Assert.Equal(reservation.Id, access.ReservationId);
    }

    private static TravelPackageService CreateService(
        AppDbContext context,
        string? supabaseUrl = null,
        string? supabaseBucket = null)
    {
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string?>
            {
                ["Supabase:Url"] = supabaseUrl,
                ["Supabase:StorageBucket"] = supabaseBucket,
            })
            .Build();

        return new TravelPackageService(context, configuration);
    }

    private static async Task<Scenario> SeedAsync(AppDbContext context)
    {
        var owner = User.Create("Owner", "owner@test.local", "hash", UserRole.Owner);
        var customerA = Customer.Create("Cliente A", "a@test.local");
        var customerB = Customer.Create("Cliente B", "b@test.local");

        var package = TravelPackage.Create(
            code: "PKG-A",
            title: "Pacote A",
            slug: "pacote-a",
            destination: "Lisboa",
            country: "Portugal",
            startDate: new DateOnly(2026, 12, 10),
            endDate: new DateOnly(2026, 12, 16),
            basePrice: 5000m,
            capacity: 20,
            coverImageUrl: "packages/cover.jpg");

        var visibleItem = PackageItem.Create(
            travelPackageId: package.Id,
            type: ItemType.Hotel,
            title: "Passeio visível",
            sortOrder: 1,
            isVisibleToClient: true,
            voucherStorageKey: "vouchers/hotel-v1.pdf",
            voucherFileName: "nao-usar-como-chave.pdf");

        var hiddenItem = PackageItem.Create(
            travelPackageId: package.Id,
            type: ItemType.Tour,
            title: "Item oculto",
            sortOrder: 2,
            isVisibleToClient: false,
            voucherStorageKey: "vouchers/hidden.pdf",
            voucherFileName: "hidden.pdf");

        package.AddItem(visibleItem);
        package.AddItem(hiddenItem);
        package.Publish();

        context.Users.Add(owner);
        context.Customers.AddRange(customerA, customerB);
        context.TravelPackages.Add(package);
        await context.SaveChangesAsync();

        var reservationA = Reservation.Create(
            customerA.Id,
            package.Id,
            owner.Id,
            new DateOnly(2026, 12, 10),
            new DateOnly(2026, 12, 16));

        var reservationItemA = ReservationItem.CreateFromPackageItem(reservationA.Id, visibleItem);
        reservationA.AddItem(reservationItemA);
        reservationA.AddVoucher(Voucher.Issue(
            reservationA.Id,
            VoucherType.Hotel,
            "VCH-A",
            "{}",
            DateTimeOffset.UtcNow,
            DateTimeOffset.UtcNow.AddDays(1),
            "{}",
            reservationItemA.Id));
        reservationA.AddUsefulContact(UsefulContact.Create(
            reservationA.Id,
            "Contato A",
            ContactType.Guide,
            sortOrder: 1));
        reservationA.AddUsefulContact(UsefulContact.Create(
            reservationA.Id,
            "Contato oculto",
            ContactType.Other,
            sortOrder: 2,
            isVisibleToClient: false));

        var reservationB = Reservation.Create(
            customerB.Id,
            package.Id,
            owner.Id,
            new DateOnly(2026, 12, 10),
            new DateOnly(2026, 12, 16));

        var reservationItemB = ReservationItem.CreateFromPackageItem(reservationB.Id, visibleItem);
        reservationB.AddItem(reservationItemB);
        reservationB.AddVoucher(Voucher.Issue(
            reservationB.Id,
            VoucherType.Hotel,
            "VCH-B",
            "{}",
            DateTimeOffset.UtcNow,
            DateTimeOffset.UtcNow.AddDays(1),
            "{}",
            reservationItemB.Id));
        reservationB.AddUsefulContact(UsefulContact.Create(
            reservationB.Id,
            "Contato B",
            ContactType.Guide,
            sortOrder: 1));

        context.Reservations.AddRange(reservationA, reservationB);
        context.ClientTravelAccesses.AddRange(
            ClientTravelAccess.Create(customerA.Id, package.Id, owner.Id, reservationA.Id),
            ClientTravelAccess.Create(customerB.Id, package.Id, owner.Id, reservationB.Id));
        await context.SaveChangesAsync();

        return new Scenario(package, visibleItem, customerA, customerB);
    }

    private static AppDbContext CreateContext()
    {
        var options = new DbContextOptionsBuilder<AppDbContext>()
            .UseInMemoryDatabase($"lga-offline-tests-{Guid.NewGuid()}")
            .Options;

        return new AppDbContext(options);
    }

    private sealed record Scenario(
        TravelPackage Package,
        PackageItem VisibleItem,
        Customer CustomerA,
        Customer CustomerB);
}
