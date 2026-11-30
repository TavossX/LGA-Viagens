using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using TravelAgency.Domain.Entities;

namespace TravelAgency.Infrastructure.Persistence.Configurations;

public sealed class VoucherConfiguration : BaseEntityConfiguration<Voucher>
{
    protected override void ConfigureEntity(EntityTypeBuilder<Voucher> builder)
    {
        builder.ToTable("vouchers");

        builder.Property(x => x.Code).HasMaxLength(40).IsRequired();
        builder.Property(x => x.Type).HasConversion<string>().HasMaxLength(20).IsRequired();
        builder.Property(x => x.Status).HasConversion<string>().HasMaxLength(20).IsRequired();
        builder.Property(x => x.QrPayload).HasColumnType("text").IsRequired();
        builder.Property(x => x.SnapshotJson).HasColumnType("jsonb").IsRequired();
        builder.Property(x => x.PdfStorageKey).HasColumnType("text");
        builder.Property(x => x.Version).HasDefaultValue(1);

        builder.HasIndex(x => x.Code)
            .IsUnique()
            .HasFilter("is_deleted = false");

        builder.HasIndex(x => new { x.ReservationId, x.Status });
        builder.HasIndex(x => x.ReservationItemId);
        builder.HasIndex(x => x.ValidUntil);
    }
}
