using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using TravelAgency.Domain.Entities;

namespace TravelAgency.Infrastructure.Persistence.Configurations;

public sealed class TravelPackageConfiguration : BaseEntityConfiguration<TravelPackage>
{
    protected override void ConfigureEntity(EntityTypeBuilder<TravelPackage> builder)
    {
        builder.ToTable("travel_packages", table =>
            table.HasCheckConstraint("ck_travel_packages_dates", "end_date >= start_date"));

        builder.Property(x => x.Code).HasMaxLength(20).IsRequired();
        builder.Property(x => x.Title).HasMaxLength(200).IsRequired();
        builder.Property(x => x.Slug).HasMaxLength(220).IsRequired();
        builder.Property(x => x.Description).HasColumnType("text");
        builder.Property(x => x.Destination).HasMaxLength(150).IsRequired();
        builder.Property(x => x.Country).HasMaxLength(80).IsRequired();
        builder.Property(x => x.BasePrice).HasPrecision(18, 2);
        builder.Property(x => x.Currency).HasMaxLength(3).IsFixedLength().IsRequired();
        builder.Property(x => x.Status).HasConversion<string>().HasMaxLength(20).IsRequired();
        builder.Property(x => x.CoverImageUrl).HasColumnType("text");
        builder.Property(x => x.MetadataJson).HasColumnType("jsonb");
        builder.Property(x => x.ClientAccessExpiresAt).IsRequired(false);

        builder.HasIndex(x => x.Code)
            .IsUnique()
            .HasFilter("is_deleted = false");

        builder.HasIndex(x => x.Slug)
            .IsUnique()
            .HasFilter("is_deleted = false");

        builder.HasIndex(x => new { x.Status, x.StartDate });
        builder.HasIndex(x => new { x.Destination, x.StartDate });

        builder.HasMany(x => x.Items)
            .WithOne(x => x.TravelPackage)
            .HasForeignKey(x => x.TravelPackageId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasMany(x => x.Reservations)
            .WithOne(x => x.TravelPackage)
            .HasForeignKey(x => x.TravelPackageId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
