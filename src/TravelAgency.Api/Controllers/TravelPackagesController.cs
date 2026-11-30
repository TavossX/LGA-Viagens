using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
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
    [ProducesResponseType(typeof(PagedResult<TravelPackageSummaryDto>), StatusCodes.Status200OK)]
    public async Task<ActionResult<PagedResult<TravelPackageSummaryDto>>> GetPublished(
        [FromQuery] TravelPackageQuery query,
        CancellationToken cancellationToken)
    {
        var result = await travelPackageService.GetPublishedAsync(query, cancellationToken);
        return Ok(result);
    }

    [HttpGet("{id:guid}")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(TravelPackageDetailsDto), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<ActionResult<TravelPackageDetailsDto>> GetPublishedById(
        Guid id,
        CancellationToken cancellationToken)
    {
        var package = await travelPackageService.GetPublishedByIdAsync(id, cancellationToken);

        return package is null
            ? PackageNotFound()
            : Ok(package);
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
}
