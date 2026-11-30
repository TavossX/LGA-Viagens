using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using TravelAgency.Api.Extensions;
using TravelAgency.Application.Features.UsefulContacts;

namespace TravelAgency.Api.Controllers;

[ApiController]
[Route("api/v1/useful-contacts")]
[Authorize(Policy = AuthenticationExtensions.StaffPolicy)]
[Produces("application/json")]
public sealed class UsefulContactsController(IUsefulContactService usefulContactService) : ControllerBase
{
    [HttpGet("reservation/{reservationId:guid}")]
    [ProducesResponseType(typeof(IReadOnlyCollection<UsefulContactDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<IReadOnlyCollection<UsefulContactDto>>> GetByReservation(
        Guid reservationId,
        CancellationToken cancellationToken)
    {
        var contacts = await usefulContactService.GetByReservationAsync(reservationId, cancellationToken);
        return Ok(contacts);
    }

    [HttpGet("{id:guid}")]
    [ProducesResponseType(typeof(UsefulContactDto), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<ActionResult<UsefulContactDto>> GetById(
        Guid id,
        CancellationToken cancellationToken)
    {
        var contact = await usefulContactService.GetByIdAsync(id, cancellationToken);

        return contact is null
            ? NotFound(Problem(statusCode: StatusCodes.Status404NotFound, title: "Contato não encontrado."))
            : Ok(contact);
    }

    [HttpPost]
    [ProducesResponseType(typeof(Guid), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<Guid>> Create(
        [FromBody] UsefulContactCreateDto dto,
        CancellationToken cancellationToken)
    {
        var contactId = await usefulContactService.CreateAsync(dto, cancellationToken);
        return Created($"api/v1/useful-contacts/{contactId}", contactId);
    }

    [HttpPut("{id:guid}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Update(
        Guid id,
        [FromBody] UsefulContactUpdateDto dto,
        CancellationToken cancellationToken)
    {
        await usefulContactService.UpdateAsync(id, dto, cancellationToken);
        return NoContent();
    }

    [HttpDelete("{id:guid}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Delete(
        Guid id,
        CancellationToken cancellationToken)
    {
        await usefulContactService.DeleteAsync(id, cancellationToken);
        return NoContent();
    }
}