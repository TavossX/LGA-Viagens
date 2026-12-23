using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using TravelAgency.Application.Features.TravelPackages;
using TravelAgency.Domain.Entities;
using TravelAgency.Domain.Enums;
using TravelAgency.Infrastructure.Persistence;
using TravelAgency.Infrastructure.Services;

namespace TravelAgency.Api.Tests;

public sealed class PublicTravelPackageExposureTests
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    private static readonly string[] PrivateFieldNames =
    [
        "confirmationCode",
        "voucherStorageKey",
        "voucherFileName",
        "isVisibleToClient",
    ];

    [Fact]
    public async Task PublicDetails_DoNotExposePrivateItemFieldsOrHiddenItems()
    {
        await using var context = CreateContext();
        var package = await SeedAsync(context);

        var service = CreateService(context);
        var details = await service.GetPublishedPublicByIdAsync(package.Id);

        Assert.NotNull(details);
        var item = Assert.Single(details.Items);
        Assert.Equal("Passeio visível", item.Title);

        var json = JsonSerializer.Serialize(details, JsonOptions);

        Assert.DoesNotContain("CONF-SECRET-123", json);
        Assert.DoesNotContain("vouchers/secret-voucher.pdf", json);
        Assert.DoesNotContain("secret-voucher.pdf", json);
        Assert.DoesNotContain("Item oculto", json);

        foreach (var field in PrivateFieldNames)
            Assert.DoesNotContain(field, json, StringComparison.OrdinalIgnoreCase);
    }

    [Fact]
    public async Task PublicList_ReturnsOnlyPublishedPackagesAndNoPrivateFields()
    {
        await using var context = CreateContext();
        await SeedAsync(context);

        var service = CreateService(context);
        var result = await service.GetPublishedPublicAsync(new TravelPackageQuery { Page = 1, PageSize = 20 });

        var summary = Assert.Single(result.Items);
        Assert.Equal("Pacote público", summary.Title);

        var json = JsonSerializer.Serialize(result, JsonOptions);

        foreach (var field in PrivateFieldNames)
            Assert.DoesNotContain(field, json, StringComparison.OrdinalIgnoreCase);

        Assert.DoesNotContain("Pacote rascunho", json);
    }

    [Fact]
    public async Task PublicDetails_AreAvailableBySlugOnlyWhenPublished()
    {
        await using var context = CreateContext();
        var package = await SeedAsync(context);

        var service = CreateService(context);

        var published = await service.GetPublishedPublicBySlugAsync("pacote-publico");
        Assert.NotNull(published);
        Assert.Equal(package.Id, published.Id);

        var draft = await service.GetPublishedPublicBySlugAsync("pacote-rascunho");
        Assert.Null(draft);
    }

    private static async Task<TravelPackage> SeedAsync(AppDbContext context)
    {
        var package = TravelPackage.Create(
            code: "PUB-001",
            title: "Pacote público",
            slug: "pacote-publico",
            destination: "Gramado",
            country: "Brasil",
            startDate: new DateOnly(2026, 7, 10),
            endDate: new DateOnly(2026, 7, 15),
            basePrice: 4500m,
            capacity: 20,
            description: "Descrição pública");

        package.AddItem(PackageItem.Create(
            travelPackageId: package.Id,
            type: ItemType.Tour,
            title: "Passeio visível",
            sortOrder: 1,
            confirmationCode: "CONF-SECRET-123",
            price: 250m,
            currency: "BRL",
            isVisibleToClient: true,
            voucherStorageKey: "vouchers/secret-voucher.pdf",
            voucherFileName: "secret-voucher.pdf"));

        package.AddItem(PackageItem.Create(
            travelPackageId: package.Id,
            type: ItemType.Hotel,
            title: "Item oculto",
            sortOrder: 2,
            confirmationCode: "CONF-HIDDEN-999",
            isVisibleToClient: false,
            voucherStorageKey: "vouchers/hidden-voucher.pdf",
            voucherFileName: "hidden-voucher.pdf"));

        package.Publish();

        var draft = TravelPackage.Create(
            code: "DRAFT-001",
            title: "Pacote rascunho",
            slug: "pacote-rascunho",
            destination: "Paris",
            country: "França",
            startDate: new DateOnly(2026, 9, 1),
            endDate: new DateOnly(2026, 9, 10),
            basePrice: 12000m,
            capacity: 10);

        draft.AddItem(PackageItem.Create(
            travelPackageId: draft.Id,
            type: ItemType.Flight,
            title: "Voo rascunho",
            sortOrder: 1,
            confirmationCode: "CONF-DRAFT-000"));

        context.TravelPackages.AddRange(package, draft);
        await context.SaveChangesAsync();

        return package;
    }

    private static TravelPackageService CreateService(AppDbContext context)
    {
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string?>())
            .Build();

        return new TravelPackageService(context, configuration);
    }

    private static AppDbContext CreateContext()
    {
        var options = new DbContextOptionsBuilder<AppDbContext>()
            .UseInMemoryDatabase($"lga-public-tests-{Guid.NewGuid()}")
            .Options;

        return new AppDbContext(options);
    }
}
