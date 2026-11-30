namespace TravelAgency.Application.Common.Validation;

public static class CpfValidator
{
    public static string Normalize(string? value)
    {
        if (string.IsNullOrWhiteSpace(value))
            return string.Empty;

        return new string(value.Where(char.IsDigit).ToArray());
    }

    public static bool IsValid(string? value)
    {
        var digits = Normalize(value);

        if (digits.Length != 11 || digits.Distinct().Count() == 1)
            return false;

        var numbers = digits.Select(character => character - '0').ToArray();

        for (var position = 9; position < 11; position++)
        {
            var sum = 0;

            for (var index = 0; index < position; index++)
                sum += numbers[index] * (position + 1 - index);

            var remainder = sum % 11;
            var expectedDigit = remainder < 2 ? 0 : 11 - remainder;

            if (numbers[position] != expectedDigit)
                return false;
        }

        return true;
    }
}
