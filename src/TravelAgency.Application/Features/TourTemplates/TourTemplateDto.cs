using TravelAgency.Domain.Enums;

namespace TravelAgency.Application.Features.TourTemplates;

public sealed record TourTemplateDto(
    Guid Id,
    string Title,
    string? Description,
    ItemType Type,
    string? WhatToBring,
    string? MeetingPoint,
    string? Duration,
    string? Difficulty,
    string? ImagesJson,
    decimal? DefaultPrice,
    string? Currency,
    int SortOrder,
    bool IsActive);

public sealed record TourTemplateCreateDto(
    string Title,
    string? Description,
    ItemType Type,
    string? WhatToBring,
    string? MeetingPoint,
    string? Duration,
    string? Difficulty,
    string? ImagesJson,
    decimal? DefaultPrice,
    string? Currency,
    int SortOrder);

public sealed record TourTemplateUpdateDto(
    string Title,
    string? Description,
    ItemType Type,
    string? WhatToBring,
    string? MeetingPoint,
    string? Duration,
    string? Difficulty,
    string? ImagesJson,
    decimal? DefaultPrice,
    string? Currency,
    int SortOrder,
    bool IsActive);