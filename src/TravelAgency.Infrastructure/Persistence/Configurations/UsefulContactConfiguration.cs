using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using TravelAgency.Domain.Entities;

namespace TravelAgency.Infrastructure.Persistence.Configurations;

public sealed class UsefulContactConfiguration : BaseEntityConfiguration<UsefulContact>
{
    protected override void ConfigureEntity(EntityTypeBuilder<UsefulContact> builder)
    {
        builder.ToTable("useful_contacts");

        builder.Property(x => x.Name).HasMaxLength(150).IsRequired();
        builder.Property(x => x.Role).HasMaxLength(100);
        builder.Property(x => x.Phone).HasMaxLength(30);
        builder.Property(x => x.Email).HasMaxLength(200);
        builder.Property(x => x.WhatsApp).HasMaxLength(30);
        builder.Property(x => x.Notes).HasColumnType("text");
        builder.Property(x => x.Type).HasConversion<string>().HasMaxLength(30).IsRequired();
        builder.Property(x => x.IsVisibleToClient).HasDefaultValue(true);

        builder.HasIndex(x => new { x.ReservationId, x.SortOrder });
        builder.HasIndex(x => x.Type);

        builder.HasOne(x => x.Reservation)
            .WithMany(x => x.UsefulContacts)
            .HasForeignKey(x => x.ReservationId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}