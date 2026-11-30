using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using TravelAgency.Domain.Entities;

namespace TravelAgency.Infrastructure.Persistence.Configurations;

public sealed class TravelerConfiguration : BaseEntityConfiguration<Traveler>
{
    protected override void ConfigureEntity(EntityTypeBuilder<Traveler> builder)
    {
        builder.ToTable("travelers");

        builder.Property(x => x.FullName).HasMaxLength(150).IsRequired();
        builder.Property(x => x.Document).HasMaxLength(20);
        builder.Property(x => x.DocumentType).HasConversion<string>().HasMaxLength(10);
        builder.Property(x => x.Type).HasConversion<string>().HasMaxLength(10).IsRequired();
        builder.Property(x => x.Email).HasMaxLength(254);
        builder.Property(x => x.Phone).HasMaxLength(20);
        builder.Property(x => x.SpecialNeeds).HasMaxLength(500);

        builder.HasIndex(x => x.ReservationId);
        builder.HasIndex(x => new { x.ReservationId, x.IsPrimary });
    }
}
