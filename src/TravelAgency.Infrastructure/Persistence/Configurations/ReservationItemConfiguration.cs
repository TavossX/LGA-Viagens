using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using TravelAgency.Domain.Entities;

namespace TravelAgency.Infrastructure.Persistence.Configurations;

public sealed class ReservationItemConfiguration : BaseEntityConfiguration<ReservationItem>
{
    protected override void ConfigureEntity(EntityTypeBuilder<ReservationItem> builder)
    {
        builder.ToTable("reservation_items");

        builder.Property(x => x.Type).HasConversion<string>().HasMaxLength(30).IsRequired();
        builder.Property(x => x.Title).HasMaxLength(200).IsRequired();
        builder.Property(x => x.Description).HasColumnType("text");
        builder.Property(x => x.Location).HasMaxLength(200);
        builder.Property(x => x.SupplierName).HasMaxLength(150);
        builder.Property(x => x.ConfirmationCode).HasMaxLength(50);
        builder.Property(x => x.Notes).HasColumnType("text");
        builder.Property(x => x.UnitPrice).HasPrecision(18, 2);
        builder.Property(x => x.TotalAmount).HasPrecision(18, 2);
        builder.Property(x => x.Currency).HasMaxLength(3).IsFixedLength().IsRequired();
        builder.Property(x => x.DetailsJson).HasColumnType("jsonb");
        builder.Property(x => x.IsVisibleToClient).HasDefaultValue(false);
        builder.Property(x => x.VoucherStorageKey).HasMaxLength(500);
        builder.Property(x => x.VoucherFileName).HasMaxLength(255);

        builder.HasIndex(x => new { x.ReservationId, x.SortOrder });
        builder.HasIndex(x => x.PackageItemId);

        builder.HasMany(x => x.Vouchers)
            .WithOne(x => x.ReservationItem)
            .HasForeignKey(x => x.ReservationItemId)
            .OnDelete(DeleteBehavior.SetNull);
    }
}
