using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using TravelAgency.Domain.Entities;

namespace TravelAgency.Infrastructure.Persistence.Configurations;

public sealed class FinancialTransactionConfiguration : BaseEntityConfiguration<FinancialTransaction>
{
    protected override void ConfigureEntity(EntityTypeBuilder<FinancialTransaction> builder)
    {
        builder.ToTable("financial_transactions");

        builder.Property(x => x.Type).HasConversion<string>().HasMaxLength(20).IsRequired();
        builder.Property(x => x.Category).HasMaxLength(50).IsRequired();
        builder.Property(x => x.Description).HasMaxLength(200).IsRequired();
        builder.Property(x => x.Amount).HasPrecision(18, 2);
        builder.Property(x => x.Currency).HasMaxLength(3).IsFixedLength().IsRequired();
        builder.Property(x => x.Status).HasConversion<string>().HasMaxLength(20).IsRequired();
        builder.Property(x => x.PaymentMethod).HasConversion<string>().HasMaxLength(30);
        builder.Property(x => x.ExternalReference).HasMaxLength(100);
        builder.Property(x => x.MetadataJson).HasColumnType("jsonb");

        builder.HasIndex(x => new { x.DueDate, x.Status });
        builder.HasIndex(x => x.ReservationId);
        builder.HasIndex(x => x.SupplierId);

        builder.HasMany(x => x.Payments)
            .WithOne(x => x.FinancialTransaction)
            .HasForeignKey(x => x.FinancialTransactionId)
            .OnDelete(DeleteBehavior.SetNull);
    }
}
