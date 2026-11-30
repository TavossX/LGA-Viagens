using System.Text.Json;
using Microsoft.AspNetCore.Mvc;

namespace TravelAgency.Api.Extensions;

public static class ProblemDetailsResponseExtensions
{
    private static readonly JsonSerializerOptions SerializerOptions = new(JsonSerializerDefaults.Web);

    public static async Task WriteProblemDetailsAsync(
        this HttpResponse response,
        ProblemDetails problem,
        CancellationToken cancellationToken = default)
    {
        response.ContentType = "application/problem+json";

        await JsonSerializer.SerializeAsync(
            response.Body,
            problem,
            SerializerOptions,
            cancellationToken);
    }
}
