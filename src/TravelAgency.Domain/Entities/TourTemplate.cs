using TravelAgency.Domain.Common;
using TravelAgency.Domain.Enums;

namespace TravelAgency.Domain.Entities;

public sealed class TourTemplate : BaseEntity
{
    public string Title { get; private set; } = null!;
    public string? Description { get; private set; }
    public ItemType Type { get; private set; } = ItemType.Tour;
    public string? WhatToBring { get; private set; }
    public string? MeetingPoint { get; private set; }
    public string? Duration { get; private set; }
    public string? Difficulty { get; private set; }
    public string? ImagesJson { get; private set; }
    public decimal? DefaultPrice { get; private set; }
    public string? Currency { get; private set; }
    public int SortOrder { get; private set; }
    public bool IsActive { get; private set; } = true;

    private TourTemplate()
    {
    }

    public static TourTemplate Create(
        string title,
        string? description = null,
        ItemType type = ItemType.Tour,
        string? whatToBring = null,
        string? meetingPoint = null,
        string? duration = null,
        string? difficulty = null,
        string? imagesJson = null,
        decimal? defaultPrice = null,
        string? currency = null,
        int sortOrder = 0)
    {
        if (string.IsNullOrWhiteSpace(title))
            throw new DomainException("O título do modelo de passeio é obrigatório.");

        return new TourTemplate
        {
            Title = title.Trim(),
            Description = description?.Trim(),
            Type = type,
            WhatToBring = whatToBring?.Trim(),
            MeetingPoint = meetingPoint?.Trim(),
            Duration = duration?.Trim(),
            Difficulty = difficulty?.Trim(),
            ImagesJson = imagesJson,
            DefaultPrice = defaultPrice,
            Currency = currency?.Trim().ToUpperInvariant() ?? "BRL",
            SortOrder = sortOrder,
            IsActive = true
        };
    }

    public void Update(
        string title,
        string? description,
        ItemType type,
        string? whatToBring,
        string? meetingPoint,
        string? duration,
        string? difficulty,
        string? imagesJson,
        decimal? defaultPrice,
        string? currency,
        int sortOrder,
        bool isActive)
    {
        if (string.IsNullOrWhiteSpace(title))
            throw new DomainException("O título do modelo de passeio é obrigatório.");

        Title = title.Trim();
        Description = description?.Trim();
        Type = type;
        WhatToBring = whatToBring?.Trim();
        MeetingPoint = meetingPoint?.Trim();
        Duration = duration?.Trim();
        Difficulty = difficulty?.Trim();
        ImagesJson = imagesJson;
        DefaultPrice = defaultPrice;
        Currency = currency?.Trim().ToUpperInvariant() ?? "BRL";
        SortOrder = sortOrder;
        IsActive = isActive;
        MarkAsUpdated();
    }

    public void Activate()
    {
        IsActive = true;
        MarkAsUpdated();
    }

    public void Deactivate()
    {
        IsActive = false;
        MarkAsUpdated();
    }
}