using Microsoft.Extensions.DependencyInjection;
using TravelAgency.Application.Common.Security;
using TravelAgency.Application.Features.Auth;
using TravelAgency.Application.Features.ClientAccess;
using TravelAgency.Application.Features.Customer;
using TravelAgency.Application.Features.Customers;
using TravelAgency.Application.Features.Notifications;
using TravelAgency.Application.Features.TourTemplates;
using TravelAgency.Application.Features.TravelPackages;
using TravelAgency.Application.Features.UsefulContacts;
using TravelAgency.Infrastructure.Persistence;
using TravelAgency.Infrastructure.Security;
using TravelAgency.Infrastructure.Services;

namespace TravelAgency.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructure(this IServiceCollection services)
    {
        services.AddSingleton<IPasswordHasherService, PasswordHasherService>();
        services.AddScoped<ITokenService, JwtTokenService>();
        services.AddScoped<IAuthService, AuthService>();
        services.AddScoped<ICustomerRegistrationAvailabilityChecker, CustomerRegistrationAvailabilityChecker>();
        services.AddScoped<ICustomerDirectoryService, CustomerDirectoryService>();
        services.AddScoped<ICustomerCommandService, CustomerCommandService>();
        services.AddScoped<ITravelPackageService, TravelPackageService>();
        services.AddScoped<ITravelPackageCommandService, TravelPackageCommandService>();
        services.AddScoped<IClientTravelAccessService, ClientTravelAccessService>();
        services.AddScoped<ICustomerReservationService, CustomerReservationService>();
        services.AddScoped<ICustomerAccountService, CustomerAccountService>();
        services.AddScoped<ITourTemplateService, TourTemplateService>();
        services.AddScoped<ITourTemplateCommandService, TourTemplateCommandService>();
        services.AddScoped<IUsefulContactService, UsefulContactService>();
        services.AddScoped<INotificationService, NotificationService>();
        services.AddScoped<INotificationCommandService, NotificationCommandService>();
        services.AddScoped<DevelopmentDataSeeder>();

        return services;
    }
}
