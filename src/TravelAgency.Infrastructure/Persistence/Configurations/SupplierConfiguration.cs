using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using TravelAgency.Domain.Entities;

namespace TravelAgency.Infrastructure.Persistence.Configurations;

public sealed class SupplierConfiguration : BaseEntityConfiguration<Supplier>
{
    protected override void ConfigureEntity(EntityTypeBuilder<Supplier> builder)
    {
        builder.ToTable("suppliers");

        builder.Property(x => x.LegalName).HasMaxLength(150).IsRequired();
        builder.Property(x => x.TradeName).HasMaxLength(150).IsRequired();
        builder.Property(x => x.Document).HasMaxLength(20);
        builder.Property(x => x.DocumentType).HasConversion<string>().HasMaxLength(10);
        builder.Property(x => x.Type).HasConversion<string>().HasMaxLength(30).IsRequired();
        builder.Property(x => x.Email).HasMaxLength(254);
        builder.Property(x => x.Phone).HasMaxLength(20);
        builder.Property(x => x.ContactName).HasMaxLength(150);
        builder.Property(x => x.Website).HasMaxLength(254);
        builder.Property(x => x.Notes).HasMaxLength(2000);
        builder.Property(x => x.IsActive).HasDefaultValue(true);

        builder.HasIndex(x => x.TradeName);
        builder.HasIndex(x => x.Document)
            .IsUnique()
            .HasFilter("document IS NOT NULL AND is_deleted = false");

        builder.HasMany(x => x.Addresses)
            .WithOne(x => x.Supplier)
            .HasForeignKey(x => x.SupplierId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasMany(x => x.PackageItems)
            .WithOne(x => x.Supplier)
            .HasForeignKey(x => x.SupplierId)
            .OnDelete(DeleteBehavior.SetNull);

        builder.HasMany(x => x.FinancialTransactions)
            .WithOne(x => x.Supplier)
            .HasForeignKey(x => x.SupplierId)
            .OnDelete(DeleteBehavior.SetNull);
    }
}
