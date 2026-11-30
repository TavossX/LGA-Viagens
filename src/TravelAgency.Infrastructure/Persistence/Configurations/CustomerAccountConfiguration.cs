using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using TravelAgency.Domain.Entities;

namespace TravelAgency.Infrastructure.Persistence.Configurations;

public sealed class CustomerAccountConfiguration : BaseEntityConfiguration<CustomerAccount>
{
    protected override void ConfigureEntity(EntityTypeBuilder<CustomerAccount> builder)
    {
        builder.ToTable("customer_accounts");

        builder.Property(x => x.Email).HasMaxLength(254).IsRequired();
        builder.Property(x => x.PasswordHash).IsRequired();
        builder.Property(x => x.Phone).HasMaxLength(20);
        builder.Property(x => x.IsActive).HasDefaultValue(true);

        builder.HasIndex(x => x.Email)
            .IsUnique()
            .HasFilter("is_deleted = false");

        builder.HasIndex(x => x.CustomerId)
            .IsUnique()
            .HasFilter("is_deleted = false");

        builder.HasOne(x => x.Customer)
            .WithOne(x => x.Account)
            .HasForeignKey<CustomerAccount>(x => x.CustomerId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasMany(x => x.RefreshTokens)
            .WithOne(x => x.CustomerAccount)
            .HasForeignKey(x => x.CustomerAccountId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasMany(x => x.AuditLogs)
            .WithOne(x => x.CustomerAccount)
            .HasForeignKey(x => x.CustomerAccountId)
            .OnDelete(DeleteBehavior.SetNull);
    }
}
