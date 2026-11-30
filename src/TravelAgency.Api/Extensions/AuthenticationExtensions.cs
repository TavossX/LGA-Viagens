using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.IdentityModel.Tokens;
using TravelAgency.Application.Common.Security;

namespace TravelAgency.Api.Extensions;

public static class AuthenticationExtensions
{
    public const string StaffScheme = "Staff";
    public const string CustomerScheme = "Customer";
    public const string StaffPolicy = "StaffOnly";
    public const string CustomerPolicy = "CustomerOnly";

    public static IServiceCollection AddDualJwtAuthentication(
        this IServiceCollection services,
        JwtOptions jwtOptions)
    {
        services
            .AddAuthentication(options =>
            {
                options.DefaultScheme = StaffScheme;
                options.DefaultChallengeScheme = StaffScheme;
                options.DefaultForbidScheme = StaffScheme;
            })
            .AddJwtBearer(
                StaffScheme,
                options => ConfigureJwtBearer(options, jwtOptions, jwtOptions.StaffAudience, "staff"))
            .AddJwtBearer(
                CustomerScheme,
                options => ConfigureJwtBearer(options, jwtOptions, jwtOptions.CustomerAudience, "customer"));

        services.AddAuthorization(options =>
        {
            options.AddPolicy(StaffPolicy, policy =>
            {
                policy.AddAuthenticationSchemes(StaffScheme);
                policy.RequireAuthenticatedUser();
                policy.RequireRole("Owner", "Admin", "Operator", "Finance");
                policy.RequireClaim("token_type", "staff");
            });

            options.AddPolicy(CustomerPolicy, policy =>
            {
                policy.AddAuthenticationSchemes(CustomerScheme);
                policy.RequireAuthenticatedUser();
                policy.RequireRole("Customer");
                policy.RequireClaim("token_type", "customer");
            });
        });

        return services;
    }

    private static void ConfigureJwtBearer(
        JwtBearerOptions options,
        JwtOptions jwtOptions,
        string audience,
        string tokenType)
    {
        options.MapInboundClaims = false;
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = jwtOptions.Issuer,
            ValidateAudience = true,
            ValidAudience = audience,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtOptions.Secret)),
            ValidateLifetime = true,
            ClockSkew = TimeSpan.FromSeconds(30),
            NameClaimType = "sub",
            RoleClaimType = "role"
        };

        options.Events = new JwtBearerEvents
        {
            OnChallenge = async context =>
            {
                context.HandleResponse();
                context.Response.StatusCode = StatusCodes.Status401Unauthorized;

                var problem = new ProblemDetails
                {
                    Status = StatusCodes.Status401Unauthorized,
                    Title = "Não autenticado.",
                    Detail = $"Informe um token JWT válido do tipo '{tokenType}'.",
                    Instance = context.Request.Path.Value
                };

                await context.Response.WriteProblemDetailsAsync(
                    problem,
                    context.HttpContext.RequestAborted);
            },
            OnForbidden = async context =>
            {
                context.Response.StatusCode = StatusCodes.Status403Forbidden;

                var problem = new ProblemDetails
                {
                    Status = StatusCodes.Status403Forbidden,
                    Title = "Acesso negado.",
                    Detail = "O token informado não possui permissão para acessar este recurso.",
                    Instance = context.Request.Path.Value
                };

                await context.Response.WriteProblemDetailsAsync(
                    problem,
                    context.HttpContext.RequestAborted);
            }
        };
    }
}
