using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using TravelAgency.Api.Extensions;
using TravelAgency.Application.Features.Auth;

namespace TravelAgency.Api.Controllers;

[ApiController]
[Route("api/v1/auth")]
[Produces("application/json")]
public sealed class AuthController(IAuthService authService) : ControllerBase
{
    [HttpPost("staff/login")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(LoginResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ValidationProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<LoginResponse>> StaffLogin(
        [FromBody] StaffLoginRequest request,
        CancellationToken cancellationToken)
    {
        var response = await authService.StaffLoginAsync(request, cancellationToken);

        if (response is null)
        {
            return Problem(
                statusCode: StatusCodes.Status401Unauthorized,
                title: "Credenciais inválidas.",
                detail: "E-mail ou senha inválidos.");
        }

        return Ok(response);
    }

    [HttpPost("customer/login")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(LoginResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ValidationProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<LoginResponse>> CustomerLogin(
        [FromBody] CustomerLoginRequest request,
        CancellationToken cancellationToken)
    {
        var response = await authService.CustomerLoginAsync(request, cancellationToken);

        if (response is null)
        {
            return Problem(
                statusCode: StatusCodes.Status401Unauthorized,
                title: "Credenciais inválidas.",
                detail: "E-mail ou senha inválidos.");
        }

        return Ok(response);
    }

    [HttpPost("customer/register")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(LoginResponse), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ValidationProblemDetails), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status409Conflict)]
    public async Task<ActionResult<LoginResponse>> CustomerRegister(
        [FromBody] CustomerRegisterRequest request,
        CancellationToken cancellationToken)
    {
        var response = await authService.RegisterCustomerAsync(request, cancellationToken);

        if (response is null)
        {
            return Problem(
                statusCode: StatusCodes.Status409Conflict,
                title: "Cadastro não permitido.",
                detail: "E-mail ou CPF já cadastrado.");
        }

        return Created("/api/v1/auth/customer/me", response);
    }

    [HttpGet("staff/me")]
    [Authorize(Policy = AuthenticationExtensions.StaffPolicy)]
    [ProducesResponseType(typeof(AuthenticatedUserResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    public ActionResult<AuthenticatedUserResponse> StaffMe()
    {
        return Ok(ToAuthenticatedUser());
    }

    [HttpGet("customer/me")]
    [Authorize(Policy = AuthenticationExtensions.CustomerPolicy)]
    [ProducesResponseType(typeof(AuthenticatedUserResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status403Forbidden)]
    public ActionResult<AuthenticatedUserResponse> CustomerMe()
    {
        return Ok(ToAuthenticatedUser());
    }

    private AuthenticatedUserResponse ToAuthenticatedUser()
    {
        return new AuthenticatedUserResponse(
            User.FindFirstValue("sub"),
            User.FindFirstValue("name"),
            User.FindFirstValue("email"),
            User.FindFirstValue("role"),
            User.FindFirstValue("token_type"),
            User.FindFirstValue("customer_id"));
    }
}
