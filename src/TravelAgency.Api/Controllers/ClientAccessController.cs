using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using TravelAgency.Api.Extensions;
using TravelAgency.Application.Features.ClientAccess;

namespace TravelAgency.Api.Controllers;

[ApiController]
[Route("api/v1/travel-packages/admin/{packageId:guid}/access")]
[Authorize(Policy = AuthenticationExtensions.StaffPolicy)]
[Produces("application/json")]
public sealed class ClientAccessController(IClientTravelAccessService clientTravelAccessService) : ControllerBase
{
    [HttpGet]
    [ProducesResponseType(typeof(IReadOnlyCollection<ClientTravelAccessDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<IReadOnlyCollection<ClientTravelAccessDto>>> GetByPackage(
        Guid packageId,
        CancellationToken cancellationToken)
    {
        var accesses = await clientTravelAccessService.GetByPackageAsync(packageId, cancellationToken);
        return Ok(accesses);
    }

    [HttpPost]
    [ProducesResponseType(typeof(Guid), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<Guid>> Grant(
        Guid packageId,
        [FromBody] GrantClientAccessRequest request,
        CancellationToken cancellationToken)
    {
        if (!Guid.TryParse(User.FindFirstValue("sub"), out var grantedByUserId))
            return Problem(
                statusCode: StatusCodes.Status401Unauthorized,
                title: "Usuário não identificado.",
                detail: "O token informado não contém o identificador do usuário.");

        var accessId = await clientTravelAccessService.GrantAsync(
            packageId,
            request,
            grantedByUserId,
            cancellationToken);

        return Created($"api/v1/travel-packages/admin/{packageId}/access/{accessId}", accessId);
    }

    [HttpDelete("{accessId:guid}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Revoke(
        Guid packageId,
        Guid accessId,
        CancellationToken cancellationToken)
    {
        await clientTravelAccessService.RevokeAsync(packageId, accessId, cancellationToken);
        return NoContent();
    }
}
