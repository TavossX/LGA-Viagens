using FluentValidation;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TravelAgency.Api.Extensions;
using TravelAgency.Domain.Common;

namespace TravelAgency.Api.Middleware;

public sealed class ExceptionHandlingMiddleware(
    RequestDelegate next,
    ILogger<ExceptionHandlingMiddleware> logger,
    IHostEnvironment environment)
{
    public async Task InvokeAsync(HttpContext context)
    {
        try
        {
            await next(context);
        }
        catch (Exception exception)
        {
            await HandleExceptionAsync(context, exception);
        }
    }

    private async Task HandleExceptionAsync(HttpContext context, Exception exception)
    {
        var traceId = context.TraceIdentifier;

        if (context.Response.HasStarted)
        {
            logger.LogError(
                exception,
                "Não foi possível tratar a exceção porque a resposta já foi iniciada. TraceId: {TraceId}",
                traceId);
            return;
        }

        var (statusCode, title, detail) = exception switch
        {
            ValidationException => (
                StatusCodes.Status400BadRequest,
                "Falha de validação.",
                "Um ou mais campos são inválidos."),
            DomainException domainException => (
                StatusCodes.Status400BadRequest,
                "Regra de negócio violada.",
                domainException.Message),
            BadHttpRequestException badRequestException => (
                StatusCodes.Status400BadRequest,
                "Requisição inválida.",
                badRequestException.Message),
            DbUpdateConcurrencyException => (
                StatusCodes.Status409Conflict,
                "Conflito de concorrência.",
                "O registro foi alterado por outro usuário. Recarregue os dados e tente novamente."),
            KeyNotFoundException => (
                StatusCodes.Status404NotFound,
                "Recurso não encontrado.",
                "O recurso solicitado não foi encontrado."),
            UnauthorizedAccessException => (
                StatusCodes.Status403Forbidden,
                "Acesso negado.",
                "Você não tem permissão para executar esta operação."),
            _ => (
                StatusCodes.Status500InternalServerError,
                "Erro interno do servidor.",
                "Ocorreu um erro inesperado ao processar a solicitação.")
        };

        if (statusCode >= StatusCodes.Status500InternalServerError)
        {
            logger.LogError(
                exception,
                "Erro não tratado. TraceId: {TraceId}",
                traceId);
        }
        else
        {
            logger.LogWarning(
                exception,
                "Erro tratado: {Title}. TraceId: {TraceId}",
                title,
                traceId);
        }

        var problem = new ProblemDetails
        {
            Status = statusCode,
            Title = title,
            Detail = detail,
            Instance = context.Request.Path.Value
        };

        problem.Extensions["traceId"] = traceId;

        if (exception is ValidationException validationException)
        {
            problem.Extensions["errors"] = validationException.Errors
                .GroupBy(error => error.PropertyName)
                .ToDictionary(
                    group => group.Key,
                    group => group.Select(error => error.ErrorMessage).ToArray());
        }

        if (environment.IsDevelopment() && statusCode >= StatusCodes.Status500InternalServerError)
            problem.Extensions["exception"] = exception.ToString();

        context.Response.Clear();
        context.Response.StatusCode = statusCode;

        await context.Response.WriteProblemDetailsAsync(problem, context.RequestAborted);
    }
}
