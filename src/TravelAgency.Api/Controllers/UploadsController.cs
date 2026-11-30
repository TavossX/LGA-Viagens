using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using TravelAgency.Api.Extensions;

namespace TravelAgency.Api.Controllers;

[ApiController]
[Route("api/v1/uploads")]
[Produces("application/json")]
public sealed class UploadsController(IWebHostEnvironment environment) : ControllerBase
{
    private const long MaxFileSize = 5 * 1024 * 1024;
    private const long MaxRequestSize = MaxFileSize + (64 * 1024);

    private static readonly IReadOnlyDictionary<string, string> AllowedContentTypes =
        new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
        {
            ["image/jpeg"] = ".jpg",
            ["image/png"] = ".png",
            ["image/webp"] = ".webp",
        };

    [HttpPost("images")]
    [Authorize(Policy = AuthenticationExtensions.StaffPolicy)]
    [Consumes("multipart/form-data")]
    [RequestSizeLimit(MaxRequestSize)]
    [ProducesResponseType(typeof(UploadImageResponse), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<UploadImageResponse>> UploadImage(
        [FromForm] IFormFile file,
        CancellationToken cancellationToken)
    {
        if (file is null || file.Length == 0)
        {
            return BadRequestProblem(
                "Arquivo inválido.",
                "Selecione uma imagem para enviar.");
        }

        if (file.Length > MaxFileSize)
        {
            return BadRequestProblem(
                "Arquivo muito grande.",
                "A imagem deve ter no máximo 5 MB.");
        }

        if (!AllowedContentTypes.TryGetValue(file.ContentType, out var extension))
        {
            return BadRequestProblem(
                "Formato não suportado.",
                "Envie uma imagem nos formatos JPG, PNG ou WEBP.");
        }

        await using var memoryStream = new MemoryStream();
        await file.CopyToAsync(memoryStream, cancellationToken);

        var content = memoryStream.ToArray();

        if (!IsSupportedImage(content))
        {
            return BadRequestProblem(
                "Arquivo inválido.",
                "O conteúdo enviado não corresponde a uma imagem válida.");
        }

        var webRootPath = environment.WebRootPath
            ?? Path.Combine(environment.ContentRootPath, "wwwroot");
        var uploadsDirectory = Path.Combine(webRootPath, "uploads", "packages");

        Directory.CreateDirectory(uploadsDirectory);

        var fileName = $"{Guid.NewGuid():N}{extension}";
        var filePath = Path.Combine(uploadsDirectory, fileName);

        await System.IO.File.WriteAllBytesAsync(filePath, content, cancellationToken);

        var url = $"{Request.Scheme}://{Request.Host}{Request.PathBase}/uploads/packages/{fileName}";

        return StatusCode(StatusCodes.Status201Created, new UploadImageResponse(url));
    }

    private static bool IsSupportedImage(ReadOnlySpan<byte> content)
    {
        if (content.Length >= 3
            && content[0] == 0xFF
            && content[1] == 0xD8
            && content[2] == 0xFF)
        {
            return true;
        }

        if (content.Length >= 8
            && content[0] == 0x89
            && content[1] == 0x50
            && content[2] == 0x4E
            && content[3] == 0x47
            && content[4] == 0x0D
            && content[5] == 0x0A
            && content[6] == 0x1A
            && content[7] == 0x0A)
        {
            return true;
        }

        return content.Length >= 12
            && content[0] == 0x52
            && content[1] == 0x49
            && content[2] == 0x46
            && content[3] == 0x46
            && content[8] == 0x57
            && content[9] == 0x45
            && content[10] == 0x42
            && content[11] == 0x50;
    }

    private ObjectResult BadRequestProblem(string title, string detail)
    {
        return Problem(
            statusCode: StatusCodes.Status400BadRequest,
            title: title,
            detail: detail);
    }
}

public sealed record UploadImageResponse(string Url);
