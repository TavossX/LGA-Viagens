using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using TravelAgency.Domain.Entities;
using TravelAgency.Domain.Enums;

namespace TravelAgency.Infrastructure.Persistence.Configurations;

public sealed class ClientTravelAccessConfiguration : IEntityTypeConfiguration<ClientTravelAccess>
{
    public void Configure(EntityTypeBuilder<ClientTravelAccess> builder)
    {
        builder.ToTable("client_travel_accesses");

        builder.HasKey(x => x.Id);

        builder.Property(x => x.CustomerId)
            .IsRequired();

        builder.Property(x => x.TravelPackageId)
            .IsRequired();

        builder.Property(x => x.ReservationId)
            .IsRequired(false);

        builder.Property(x => x.Status)
            .IsRequired()
            .HasConversion<string>()
            .HasMaxLength(20);

        builder.Property(x => x.GrantedAt)
            .IsRequired();

        builder.Property(x => x.RevokedAt)
            .IsRequired(false);

        builder.Property(x => x.ExpiresAt)
            .IsRequired(false);

        builder.Property(x => x.GrantedByUserId)
            .IsRequired();

        builder.HasIndex(x => new { x.CustomerId, x.TravelPackageId })
            .IsUnique()
            .HasDatabaseName("ix_client_travel_accesses_customer_package");

        builder.HasIndex(x => x.TravelPackageId)
            .HasDatabaseName("ix_client_travel_accesses_package");

        builder.HasIndex(x => x.CustomerId)
            .HasDatabaseName("ix_client_travel_accesses_customer");

        builder.HasIndex(x => x.Status)
            .HasDatabaseName("ix_client_travel_accesses_status");

        builder.HasIndex(x => x.ExpiresAt)
            .HasDatabaseName("ix_client_travel_accesses_expires_at");

        builder.HasOne(x => x.Customer)
            .WithMany(x => x.ClientTravelAccesses)
            .HasForeignKey(x => x.CustomerId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(x => x.TravelPackage)
            .WithMany(x => x.ClientTravelAccesses)
            .HasForeignKey(x => x.TravelPackageId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(x => x.GrantedByUser)
            .WithMany(x => x.GrantedClientTravelAccesses)
            .HasForeignKey(x => x.GrantedByUserId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(x => x.Reservation)
            .WithMany()
            .HasForeignKey(x => x.ReservationId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}