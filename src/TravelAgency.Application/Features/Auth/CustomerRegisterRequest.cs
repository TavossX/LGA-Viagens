namespace TravelAgency.Application.Features.Auth;

public sealed class CustomerRegisterRequest
{
    public string FullName { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public string Cpf { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public bool AcceptedTerms { get; set; }
}
