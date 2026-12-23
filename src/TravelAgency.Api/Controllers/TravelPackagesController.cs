using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using TravelAgency.Api.Extensions;
using TravelAgency.Application.Common.Models;
using TravelAgency.Application.Features.TravelPackages;

namespace TravelAgency.Api.Controllers;

[ApiController]
[Route("api/v1/travel-packages")]
[Produces("application/json")]
public sealed class TravelPackagesController(
    ITravelPackageService travelPackageService,
    ITravelPackageCommandService travelPackageCommandService) : ControllerBase
{
    [HttpGet]
    [AllowAnonymous]
    [ProducesResponseType(typeof(PagedResult<PublicTravelPackageSummaryDto>), StatusCodes.Status200OK)]
    public async Task<ActionResult<PagedResult<PublicTravelPackageSummaryDto>>> GetPublished(
        [FromQuery] TravelPackageQuery query,
        CancellationToken cancellationToken)
    {
        var result = await travelPackageService.GetPublishedPublicAsync(query, cancellationToken);
        return Ok(result);
    }

    [HttpGet("{id:guid}")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(PublicTravelPackageDetailsDto), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<ActionResult<PublicTravelPackageDetailsDto>> GetPublishedById(
        Guid id,
        CancellationToken cancellationToken)
    {
        var package = await travelPackageService.GetPublishedPublicByIdAsync(id, cancellationToken);

        return package is null
            ? PackageNotFound()
            : Ok(package);
    }

    [HttpGet("slug/{slug}")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(PublicTravelPackageDetailsDto), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<ActionResult<PublicTravelPackageDetailsDto>> GetPublishedBySlug(
        string slug,
        CancellationToken cancellationToken)
    {
        var package = await travelPackageService.GetPublishedPublicBySlugAsync(slug, cancellationToken);

        return package is null
            ? PackageNotFound()
            : Ok(package);
    }

    [HttpGet("{id:guid}/full")]
    [Authorize(Policy = AuthenticationExtensions.CustomerPolicy)]
    [ProducesResponseType(typeof(TravelPackageFullDto), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<ActionResult<TravelPackageFullDto>> GetPublishedFull(
        Guid id,
        CancellationToken cancellationToken)
    {
        if (!TryGetCustomerId(out var customerId))
            return CustomerNotIdentified();

        var package = await travelPackageService.GetPublishedFullAsync(id, customerId, cancellationToken);

        return package is null
            ? PackageNotFound()
            : Ok(package);
    }

    [HttpGet("{id:guid}/sync-status")]
    [Authorize(Policy = AuthenticationExtensions.CustomerPolicy)]
    [ProducesResponseType(typeof(SyncStatusDto), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<ActionResult<SyncStatusDto>> GetSyncStatus(
        Guid id,
        [FromQuery] string? etag,
        CancellationToken cancellationToken)
    {
        if (!TryGetCustomerId(out var customerId))
            return CustomerNotIdentified();

        var status = await travelPackageService.GetSyncStatusAsync(id, customerId, etag, cancellationToken);

        return status is null
            ? PackageNotFound()
            : Ok(status);
    }

    [HttpGet("{id:guid}/download-urls")]
    [Authorize(Policy = AuthenticationExtensions.CustomerPolicy)]
    [ProducesResponseType(typeof(DownloadUrlsDto), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<ActionResult<DownloadUrlsDto>> GetDownloadUrls(
        Guid id,
        CancellationToken cancellationToken)
    {
        if (!TryGetCustomerId(out var customerId))
            return CustomerNotIdentified();

        var urls = await travelPackageService.GetDownloadUrlsAsync(id, customerId, cancellationToken);

        return urls is null
            ? PackageNotFound()
            : Ok(urls);
    }

    [HttpGet("admin")]
    [Authorize(Policy = AuthenticationExtensions.StaffPolicy)]
    [ProducesResponseType(typeof(PagedResult<TravelPackageSummaryDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<PagedResult<TravelPackageSummaryDto>>> GetAll(
        [FromQuery] TravelPackageQuery query,
        CancellationToken cancellationToken)
    {
        var result = await travelPackageService.GetAllAsync(query, cancellationToken);
        return Ok(result);
    }

    [HttpGet("admin/{id:guid}")]
    [Authorize(Policy = AuthenticationExtensions.StaffPolicy)]
    [ProducesResponseType(typeof(TravelPackageDetailsDto), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<ActionResult<TravelPackageDetailsDto>> GetById(
        Guid id,
        CancellationToken cancellationToken)
    {
        var package = await travelPackageService.GetByIdAsync(id, cancellationToken);

        return package is null
            ? PackageNotFound()
            : Ok(package);
    }

    [HttpPost]
    [Authorize(Policy = AuthenticationExtensions.StaffPolicy)]
    [ProducesResponseType(typeof(Guid), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<Guid>> Create(
        [FromBody] TravelPackageCreateDto dto,
        CancellationToken cancellationToken)
    {
        var packageId = await travelPackageCommandService.CreateAsync(dto, cancellationToken);
        return Created($"api/v1/travel-packages/admin/{packageId}", packageId);
    }

    [HttpPut("{id:guid}")]
    [Authorize(Policy = AuthenticationExtensions.StaffPolicy)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Update(
        Guid id,
        [FromBody] TravelPackageCreateDto dto,
        CancellationToken cancellationToken)
    {
        await travelPackageCommandService.UpdateAsync(id, dto, cancellationToken);
        return NoContent();
    }

    [HttpPatch("{id:guid}/status")]
    [Authorize(Policy = AuthenticationExtensions.StaffPolicy)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> ChangeStatus(
        Guid id,
        [FromBody] ChangePackageStatusDto dto,
        CancellationToken cancellationToken)
    {
        await travelPackageCommandService.ChangeStatusAsync(id, dto.Status, cancellationToken);
        return NoContent();
    }

    [HttpDelete("{id:guid}")]
    [Authorize(Policy = AuthenticationExtensions.StaffPolicy)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Delete(
        Guid id,
        CancellationToken cancellationToken)
    {
        await travelPackageCommandService.DeleteAsync(id, cancellationToken);
        return NoContent();
    }

    [HttpPost("{id:guid}/duplicate")]
    [Authorize(Policy = AuthenticationExtensions.StaffPolicy)]
    [ProducesResponseType(typeof(Guid), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<ActionResult<Guid>> Duplicate(
        Guid id,
        [FromBody] DuplicateTravelPackageRequest request,
        CancellationToken cancellationToken)
    {
        var newPackageId = await travelPackageCommandService.DuplicateAsync(
            id,
            request.NewCode,
            request.NewTitle,
            request.NewStartDate,
            request.NewEndDate,
            cancellationToken);

        return Created($"api/v1/travel-packages/admin/{newPackageId}", newPackageId);
    }

    private ObjectResult PackageNotFound()
    {
        return Problem(
            statusCode: StatusCodes.Status404NotFound,
            title: "Pacote não encontrado.",
            detail: "O pacote solicitado não existe ou não está disponível.");
    }

    private bool TryGetCustomerId(out Guid customerId)
    {
        return Guid.TryParse(User.FindFirstValue("customer_id"), out customerId)
            && customerId != Guid.Empty;
    }

    private ObjectResult CustomerNotIdentified()
    {
        return Problem(
            statusCode: StatusCodes.Status401Unauthorized,
            title: "Cliente não identificado.",
            detail: "O token informado não contém o identificador do cliente.");
    }
}
