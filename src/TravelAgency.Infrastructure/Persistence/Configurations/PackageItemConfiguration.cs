using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using TravelAgency.Domain.Entities;

namespace TravelAgency.Infrastructure.Persistence.Configurations;

public sealed class PackageItemConfiguration : BaseEntityConfiguration<PackageItem>
{
    protected override void ConfigureEntity(EntityTypeBuilder<PackageItem> builder)
    {
        builder.ToTable("package_items");

        builder.Property(x => x.Type).HasConversion<string>().HasMaxLength(30).IsRequired();
        builder.Property(x => x.Title).HasMaxLength(200).IsRequired();
        builder.Property(x => x.Description).HasColumnType("text");
        builder.Property(x => x.Location).HasMaxLength(200);
        builder.Property(x => x.ConfirmationCode).HasMaxLength(50);
        builder.Property(x => x.Notes).HasColumnType("text");
        builder.Property(x => x.Price).HasPrecision(18, 2);
        builder.Property(x => x.Currency).HasMaxLength(3).IsFixedLength();
        builder.Property(x => x.IsIncluded).HasDefaultValue(true);
        builder.Property(x => x.DetailsJson).HasColumnType("jsonb");
        builder.Property(x => x.IsVisibleToClient).HasDefaultValue(false);
        builder.Property(x => x.VoucherStorageKey).HasMaxLength(500);
        builder.Property(x => x.VoucherFileName).HasMaxLength(255);

        builder.HasIndex(x => new { x.TravelPackageId, x.SortOrder });
        builder.HasIndex(x => x.SupplierId);

        builder.HasMany(x => x.ReservationItems)
            .WithOne(x => x.PackageItem)
            .HasForeignKey(x => x.PackageItemId)
            .OnDelete(DeleteBehavior.SetNull);
    }
}
