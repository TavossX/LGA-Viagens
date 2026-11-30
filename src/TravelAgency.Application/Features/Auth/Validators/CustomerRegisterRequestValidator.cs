using FluentValidation;
using TravelAgency.Application.Common.Validation;

namespace TravelAgency.Application.Features.Auth.Validators;

public sealed class CustomerRegisterRequestValidator : AbstractValidator<CustomerRegisterRequest>
{
    public CustomerRegisterRequestValidator(
        ICustomerRegistrationAvailabilityChecker availabilityChecker)
    {
        RuleFor(x => x.FullName)
            .Cascade(CascadeMode.Stop)
            .NotEmpty().WithMessage("O nome completo é obrigatório.")
            .MinimumLength(3).WithMessage("O nome deve ter no mínimo 3 caracteres.")
            .MaximumLength(150).WithMessage("O nome deve ter no máximo 150 caracteres.");

        RuleFor(x => x.Email)
            .Cascade(CascadeMode.Stop)
            .NotEmpty().WithMessage("O e-mail é obrigatório.")
            .EmailAddress().WithMessage("Informe um e-mail válido.")
            .MaximumLength(254).WithMessage("O e-mail deve ter no máximo 254 caracteres.")
            .MustAsync((email, cancellationToken) =>
                availabilityChecker.IsEmailAvailableAsync(email, cancellationToken))
            .WithMessage("Este e-mail já está cadastrado.");

        RuleFor(x => x.Phone)
            .Cascade(CascadeMode.Stop)
            .NotEmpty().WithMessage("O telefone é obrigatório.")
            .Must(phone => BrazilianPhoneNormalizer.TryNormalize(phone, out _))
            .WithMessage("Informe um telefone válido com DDD.");

        RuleFor(x => x.Cpf)
            .Cascade(CascadeMode.Stop)
            .NotEmpty().WithMessage("O CPF é obrigatório.")
            .Must(CpfValidator.IsValid).WithMessage("Informe um CPF válido.")
            .MustAsync((cpf, cancellationToken) =>
                availabilityChecker.IsCpfAvailableAsync(cpf, cancellationToken))
            .WithMessage("Este CPF já está cadastrado.");

        RuleFor(x => x.Password)
            .Cascade(CascadeMode.Stop)
            .NotEmpty().WithMessage("A senha é obrigatória.")
            .MinimumLength(8).WithMessage("A senha deve ter no mínimo 8 caracteres.")
            .MaximumLength(100).WithMessage("A senha deve ter no máximo 100 caracteres.")
            .Matches("[A-Z]").WithMessage("A senha deve conter ao menos uma letra maiúscula.")
            .Matches("[a-z]").WithMessage("A senha deve conter ao menos uma letra minúscula.")
            .Matches("[0-9]").WithMessage("A senha deve conter ao menos um número.")
            .Matches("[^a-zA-Z0-9]").WithMessage("A senha deve conter ao menos um caractere especial.");

        RuleFor(x => x.AcceptedTerms)
            .Equal(true)
            .WithMessage("É necessário aceitar os Termos de Uso e a Política de Privacidade.");
    }
}
