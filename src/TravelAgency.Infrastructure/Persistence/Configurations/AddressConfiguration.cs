using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using TravelAgency.Domain.Entities;

namespace TravelAgency.Infrastructure.Persistence.Configurations;

public sealed class AddressConfiguration : BaseEntityConfiguration<Address>
{
    protected override void ConfigureEntity(EntityTypeBuilder<Address> builder)
    {
        builder.ToTable("addresses", table =>
            table.HasCheckConstraint(
                "ck_addresses_owner",
                "(customer_id IS NOT NULL AND supplier_id IS NULL) OR (customer_id IS NULL AND supplier_id IS NOT NULL)"));

        builder.Property(x => x.Label).HasMaxLength(50).IsRequired();
        builder.Property(x => x.Street).HasMaxLength(150).IsRequired();
        builder.Property(x => x.Number).HasMaxLength(20).IsRequired();
        builder.Property(x => x.Complement).HasMaxLength(100);
        builder.Property(x => x.District).HasMaxLength(100).IsRequired();
        builder.Property(x => x.City).HasMaxLength(100).IsRequired();
        builder.Property(x => x.State).HasMaxLength(2).IsRequired();
        builder.Property(x => x.PostalCode).HasMaxLength(10).IsRequired();
        builder.Property(x => x.Country).HasMaxLength(2).IsFixedLength().HasDefaultValue("BR").IsRequired();

        builder.HasIndex(x => x.CustomerId);
        builder.HasIndex(x => x.SupplierId);
        builder.HasIndex(x => new { x.CustomerId, x.IsPrimary });
        builder.HasIndex(x => new { x.SupplierId, x.IsPrimary });
    }
}
