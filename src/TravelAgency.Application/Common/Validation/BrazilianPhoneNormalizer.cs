namespace TravelAgency.Application.Common.Validation;

public static class BrazilianPhoneNormalizer
{
    public static string Normalize(string? value)
    {
        if (string.IsNullOrWhiteSpace(value))
            return string.Empty;

        return new string(value.Where(char.IsDigit).ToArray());
    }

    public static bool TryNormalize(string? value, out string normalized)
    {
        normalized = Normalize(value);

        if (normalized.StartsWith("55", StringComparison.Ordinal) && normalized.Length > 11)
            normalized = normalized[2..];

        return normalized.Length is 10 or 11;
    }
}
