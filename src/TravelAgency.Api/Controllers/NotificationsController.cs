using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using TravelAgency.Api.Extensions;
using TravelAgency.Application.Common.Models;
using TravelAgency.Application.Features.Notifications;
using TravelAgency.Domain.Enums;

namespace TravelAgency.Api.Controllers;

[ApiController]
[Route("api/v1/notifications")]
[Produces("application/json")]
public sealed class NotificationsController(
    INotificationService notificationService,
    INotificationCommandService notificationCommandService) : ControllerBase
{
    [HttpGet]
    [Authorize(Policy = AuthenticationExtensions.StaffPolicy)]
    [ProducesResponseType(typeof(PagedResult<NotificationDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<PagedResult<NotificationDto>>> GetAll(
        [FromQuery] NotificationQuery query,
        CancellationToken cancellationToken)
    {
        var result = await notificationService.GetAllAsync(query, cancellationToken);
        return Ok(result);
    }

    [HttpGet("customer/me")]
    [Authorize(Policy = AuthenticationExtensions.CustomerPolicy)]
    [ProducesResponseType(typeof(PagedResult<NotificationDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<PagedResult<NotificationDto>>> GetMyNotifications(
        [FromQuery] NotificationQuery query,
        CancellationToken cancellationToken)
    {
        if (!TryGetCustomerId(out var customerId))
            return Unauthorized(Problem(statusCode: StatusCodes.Status401Unauthorized, title: "Cliente não identificado."));

        query = query with { CustomerId = customerId };
        var result = await notificationService.GetAllAsync(query, cancellationToken);
        return Ok(result);
    }

    [HttpGet("{id:guid}")]
    [Authorize(Policy = AuthenticationExtensions.StaffPolicy)]
    [ProducesResponseType(typeof(NotificationDto), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<ActionResult<NotificationDto>> GetById(
        Guid id,
        CancellationToken cancellationToken)
    {
        var notification = await notificationService.GetByIdAsync(id, cancellationToken);

        return notification is null
            ? NotFound(Problem(statusCode: StatusCodes.Status404NotFound, title: "Notificação não encontrada."))
            : Ok(notification);
    }

    [HttpPost]
    [Authorize(Policy = AuthenticationExtensions.StaffPolicy)]
    [ProducesResponseType(typeof(Guid), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<Guid>> Create(
        [FromBody] NotificationCreateDto dto,
        CancellationToken cancellationToken)
    {
        var notificationId = await notificationCommandService.CreateAsync(dto, cancellationToken);
        return Created($"api/v1/notifications/{notificationId}", notificationId);
    }

    [HttpPost("send-push")]
    [Authorize(Policy = AuthenticationExtensions.StaffPolicy)]
    [ProducesResponseType(typeof(Guid), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<Guid>> SendPush(
        [FromBody] SendPushNotificationRequest request,
        CancellationToken cancellationToken)
    {
        await notificationCommandService.SendPushNotificationAsync(
            request.CustomerId,
            request.Title,
            request.Message,
            request.DataJson,
            request.Type,
            request.ReservationId,
            request.ReservationItemId,
            cancellationToken);

        return Ok(new { success = true });
    }

    [HttpPost("{id:guid}/read")]
    [Authorize(Policy = AuthenticationExtensions.CustomerPolicy)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> MarkAsRead(
        Guid id,
        CancellationToken cancellationToken)
    {
        await notificationService.MarkAsReadAsync(id, cancellationToken);
        return NoContent();
    }

    [HttpPost("customer/me/read-all")]
    [Authorize(Policy = AuthenticationExtensions.CustomerPolicy)]
    [ProducesResponseType(typeof(int), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<int>> MarkAllAsRead(
        CancellationToken cancellationToken)
    {
        if (!TryGetCustomerId(out var customerId))
            return Unauthorized(Problem(statusCode: StatusCodes.Status401Unauthorized, title: "Cliente não identificado."));

        var count = await notificationService.MarkAllAsReadAsync(customerId, cancellationToken);
        return Ok(count);
    }

    private bool TryGetCustomerId(out Guid customerId)
    {
        return Guid.TryParse(User.FindFirstValue("customer_id"), out customerId)
            && customerId != Guid.Empty;
    }
}

public sealed record SendPushNotificationRequest(
    Guid CustomerId,
    string Title,
    string Message,
    string? DataJson,
    NotificationType Type,
    Guid? ReservationId,
    Guid? ReservationItemId);