using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using TravelAgency.Domain.Entities;

namespace TravelAgency.Infrastructure.Persistence.Configurations;

public sealed class TourTemplateConfiguration : BaseEntityConfiguration<TourTemplate>
{
    protected override void ConfigureEntity(EntityTypeBuilder<TourTemplate> builder)
    {
        builder.ToTable("tour_templates");

        builder.Property(x => x.Title).HasMaxLength(200).IsRequired();
        builder.Property(x => x.Description).HasColumnType("text");
        builder.Property(x => x.Type).HasConversion<string>().HasMaxLength(30).IsRequired();
        builder.Property(x => x.WhatToBring).HasColumnType("text");
        builder.Property(x => x.MeetingPoint).HasColumnType("text");
        builder.Property(x => x.Duration).HasMaxLength(100);
        builder.Property(x => x.Difficulty).HasMaxLength(50);
        builder.Property(x => x.ImagesJson).HasColumnType("jsonb");
        builder.Property(x => x.DefaultPrice).HasPrecision(18, 2);
        builder.Property(x => x.Currency).HasMaxLength(3).IsFixedLength();
        builder.Property(x => x.IsActive).HasDefaultValue(true);

        builder.HasIndex(x => x.IsActive);
        builder.HasIndex(x => x.SortOrder);
    }
}