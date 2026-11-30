using TravelAgency.Domain.Entities;

namespace TravelAgency.Application.Common.Security;

public interface ITokenService
{
    TokenResult CreateStaffToken(User user);
    TokenResult CreateCustomerToken(CustomerAccount account);
}
