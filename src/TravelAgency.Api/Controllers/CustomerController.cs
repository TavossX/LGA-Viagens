using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using TravelAgency.Api.Extensions;
using TravelAgency.Application.Features.Customer;

namespace TravelAgency.Api.Controllers;

[ApiController]
[Route("api/v1/customer")]
[Authorize(Policy = AuthenticationExtensions.CustomerPolicy)]
[Produces("application/json")]
public sealed class CustomerController(
    ICustomerReservationService customerReservationService,
    ICustomerAccountService customerAccountService) : ControllerBase
{
    [HttpGet("reservations")]
    [ProducesResponseType(typeof(IReadOnlyCollection<CustomerReservationSummaryDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<IReadOnlyCollection<CustomerReservationSummaryDto>>> GetReservations(
        CancellationToken cancellationToken)
    {
        if (!TryGetCustomerId(out var customerId))
            return CustomerNotIdentified();

        var reservations = await customerReservationService.GetReservationsAsync(customerId, cancellationToken);
        return Ok(reservations);
    }

    [HttpGet("reservations/{id:guid}")]
    [ProducesResponseType(typeof(CustomerReservationDetailsDto), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<ActionResult<CustomerReservationDetailsDto>> GetReservation(
        Guid id,
        CancellationToken cancellationToken)
    {
        if (!TryGetCustomerId(out var customerId))
            return CustomerNotIdentified();

        var reservation = await customerReservationService.GetReservationAsync(
            customerId,
            id,
            cancellationToken);

        return reservation is null
            ? ResourceNotFound("Reserva não encontrada.", "A reserva informada não existe ou não pertence a este cliente.")
            : Ok(reservation);
    }

    [HttpGet("vouchers/{id:guid}")]
    [ProducesResponseType(typeof(CustomerVoucherDetailsDto), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<ActionResult<CustomerVoucherDetailsDto>> GetVoucher(
        Guid id,
        CancellationToken cancellationToken)
    {
        if (!TryGetCustomerId(out var customerId))
            return CustomerNotIdentified();

        var voucher = await customerReservationService.GetVoucherAsync(
            customerId,
            id,
            cancellationToken);

        return voucher is null
            ? ResourceNotFound("Voucher não encontrado.", "O voucher informado não existe ou não pertence a este cliente.")
            : Ok(voucher);
    }

    [HttpDelete("account")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> DeleteAccount(CancellationToken cancellationToken)
    {
        if (!TryGetCustomerId(out var customerId))
            return CustomerNotIdentified();

        var anonymized = await customerAccountService.AnonymizeAsync(customerId, cancellationToken);

        return anonymized
            ? NoContent()
            : ResourceNotFound("Conta não encontrada.", "A conta informada não existe ou já foi excluída.");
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

    private ObjectResult ResourceNotFound(string title, string detail)
    {
        return Problem(
            statusCode: StatusCodes.Status404NotFound,
            title: title,
            detail: detail);
    }
}
