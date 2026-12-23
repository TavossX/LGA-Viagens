using System.Net.Http.Headers;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using TravelAgency.Api.Extensions;

namespace TravelAgency.Api.Controllers;

[ApiController]
[Route("api/v1/uploads")]
[Produces("application/json")]
public sealed class UploadsController(
    IWebHostEnvironment environment,
    IConfiguration configuration,
    IHttpClientFactory httpClientFactory,
    ILogger<UploadsController> logger) : ControllerBase
{
    private const long MaxFileSize = 5 * 1024 * 1024;
    private const long MaxRequestSize = MaxFileSize + (64 * 1024);
    private const long MaxVoucherSize = 10 * 1024 * 1024;
    private const long MaxVoucherRequestSize = MaxVoucherSize + (64 * 1024);

    private static readonly IReadOnlyDictionary<string, string> AllowedContentTypes =
        new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
        {
            ["image/jpeg"] = ".jpg",
            ["image/jpg"] = ".jpg",
            ["image/png"] = ".png",
            ["image/webp"] = ".webp",
            ["image/gif"] = ".gif",
            ["image/heic"] = ".heic",
            ["image/heif"] = ".heif",
            ["image/avif"] = ".avif",
            ["image/bmp"] = ".bmp",
            ["image/tiff"] = ".tiff",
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

        var supabaseUrl = configuration["Supabase:Url"];
        var serviceRoleKey = configuration["Supabase:ServiceRoleKey"];

        if (!string.IsNullOrWhiteSpace(supabaseUrl) && !string.IsNullOrWhiteSpace(serviceRoleKey))
        {
            return await UploadToSupabaseAsync(
                content,
                file.ContentType,
                extension,
                supabaseUrl,
                serviceRoleKey,
                cancellationToken);
        }

        if (!environment.IsDevelopment())
        {
            return Problem(
                statusCode: StatusCodes.Status500InternalServerError,
                title: "Armazenamento de imagens não configurado.",
                detail: "Configure Supabase:Url e Supabase:ServiceRoleKey para habilitar o upload em produção.");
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

    [HttpPost("vouchers")]
    [Authorize(Policy = AuthenticationExtensions.StaffPolicy)]
    [Consumes("multipart/form-data")]
    [RequestSizeLimit(MaxVoucherRequestSize)]
    [ProducesResponseType(typeof(UploadVoucherResponse), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<UploadVoucherResponse>> UploadVoucher(
        [FromForm] IFormFile file,
        CancellationToken cancellationToken)
    {
        if (file is null || file.Length == 0)
        {
            return BadRequestProblem(
                "Arquivo inválido.",
                "Selecione um PDF de voucher para enviar.");
        }

        if (file.Length > MaxVoucherSize)
        {
            return BadRequestProblem(
                "Arquivo muito grande.",
                "O PDF do voucher deve ter no máximo 10 MB.");
        }

        if (!string.Equals(file.ContentType, "application/pdf", StringComparison.OrdinalIgnoreCase))
        {
            return BadRequestProblem(
                "Formato não suportado.",
                "Envie o voucher em formato PDF.");
        }

        await using var memoryStream = new MemoryStream();
        await file.CopyToAsync(memoryStream, cancellationToken);

        var content = memoryStream.ToArray();

        if (!IsPdf(content))
        {
            return BadRequestProblem(
                "Arquivo inválido.",
                "O conteúdo enviado não corresponde a um PDF válido.");
        }

        var fileName = Path.GetFileName(file.FileName);
        if (string.IsNullOrWhiteSpace(fileName))
            fileName = "voucher.pdf";

        var objectName = $"{Guid.NewGuid():N}.pdf";
        var supabaseUrl = configuration["Supabase:Url"];
        var serviceRoleKey = configuration["Supabase:ServiceRoleKey"];

        if (!string.IsNullOrWhiteSpace(supabaseUrl) && !string.IsNullOrWhiteSpace(serviceRoleKey))
        {
            var bucket = configuration["Supabase:StorageBucket"] ?? "package-images";
            var objectPath = $"vouchers/{objectName}";
            var baseUrl = supabaseUrl.TrimEnd('/');

            using var request = new HttpRequestMessage(
                HttpMethod.Post,
                $"{baseUrl}/storage/v1/object/{bucket}/{objectPath}");
            request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", serviceRoleKey);
            request.Headers.Add("x-upsert", "true");
            request.Content = new ByteArrayContent(content);
            request.Content.Headers.ContentType = new MediaTypeHeaderValue("application/pdf");

            using var response = await httpClientFactory.CreateClient().SendAsync(request, cancellationToken);

            if (!response.IsSuccessStatusCode)
            {
                var error = await response.Content.ReadAsStringAsync(cancellationToken);
                logger.LogError(
                    "Falha ao enviar voucher para o Supabase Storage: {StatusCode} {Error}",
                    response.StatusCode,
                    error);

                return Problem(
                    statusCode: StatusCodes.Status502BadGateway,
                    title: "Falha no armazenamento de vouchers.",
                    detail: "Não foi possível salvar o PDF. Tente novamente.");
            }

            var publicUrl = $"{baseUrl}/storage/v1/object/public/{bucket}/{objectPath}";
            return StatusCode(
                StatusCodes.Status201Created,
                new UploadVoucherResponse(objectPath, fileName, publicUrl));
        }

        if (!environment.IsDevelopment())
        {
            return Problem(
                statusCode: StatusCodes.Status500InternalServerError,
                title: "Armazenamento de vouchers não configurado.",
                detail: "Configure Supabase:Url e Supabase:ServiceRoleKey para habilitar o upload em produção.");
        }

        var webRootPath = environment.WebRootPath
            ?? Path.Combine(environment.ContentRootPath, "wwwroot");
        var uploadsDirectory = Path.Combine(webRootPath, "uploads", "vouchers");

        Directory.CreateDirectory(uploadsDirectory);

        var filePath = Path.Combine(uploadsDirectory, objectName);
        await System.IO.File.WriteAllBytesAsync(filePath, content, cancellationToken);

        var url = $"{Request.Scheme}://{Request.Host}{Request.PathBase}/uploads/vouchers/{objectName}";
        return StatusCode(
            StatusCodes.Status201Created,
            new UploadVoucherResponse(url, fileName, url));
    }

    private async Task<ActionResult<UploadImageResponse>> UploadToSupabaseAsync(
        byte[] content,
        string contentType,
        string extension,
        string supabaseUrl,
        string serviceRoleKey,
        CancellationToken cancellationToken)
    {
        var bucket = configuration["Supabase:StorageBucket"] ?? "package-images";
        var fileName = $"{Guid.NewGuid():N}{extension}";
        var objectPath = $"packages/{fileName}";
        var baseUrl = supabaseUrl.TrimEnd('/');

        using var request = new HttpRequestMessage(
            HttpMethod.Post,
            $"{baseUrl}/storage/v1/object/{bucket}/{objectPath}");
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", serviceRoleKey);
        request.Headers.Add("x-upsert", "true");
        request.Content = new ByteArrayContent(content);
        request.Content.Headers.ContentType = new MediaTypeHeaderValue(contentType);

        using var response = await httpClientFactory.CreateClient().SendAsync(request, cancellationToken);

        if (!response.IsSuccessStatusCode)
        {
            var error = await response.Content.ReadAsStringAsync(cancellationToken);
            logger.LogError(
                "Falha ao enviar imagem para o Supabase Storage: {StatusCode} {Error}",
                response.StatusCode,
                error);

            return Problem(
                statusCode: StatusCodes.Status502BadGateway,
                title: "Falha no armazenamento de imagens.",
                detail: "Não foi possível salvar a imagem. Tente novamente.");
        }

        var url = $"{baseUrl}/storage/v1/object/public/{bucket}/{objectPath}";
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

    private static bool IsPdf(ReadOnlySpan<byte> content)
    {
        return content.Length >= 5
            && content[0] == 0x25
            && content[1] == 0x50
            && content[2] == 0x44
            && content[3] == 0x46
            && content[4] == 0x2D;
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

public sealed record UploadVoucherResponse(string StorageKey, string FileName, string Url);
