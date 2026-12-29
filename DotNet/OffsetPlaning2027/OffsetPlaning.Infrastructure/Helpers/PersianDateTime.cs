using System.Globalization;

namespace OffsetPlaning.Infrastructure.Helpers
{
    public static class PersianDateTime
    {
        public static string GetDateTime()
        {
            return GetDate(DateTime.Now);
        }

        public static string GetDate()
        {
            return GetDate(DateTime.Today);
        }

        public static string GetDate(DateTime date)
        {
            var pc = new PersianCalendar();
            return $"{pc.GetYear(date):0000}/{pc.GetMonth(date):00}/{pc.GetDayOfMonth(date):00}";
        }

        public static string GetDateBeforeDays(int days)
        {
            return GetDate(DateTime.Today.AddDays(-days));
        }

        public static string ToEnglishDigits(string? input)
        {
            if (string.IsNullOrWhiteSpace(input)) return string.Empty;
            var chars = input.Trim().ToCharArray();
            for (int i = 0; i < chars.Length; i++)
            {
                if (chars[i] >= '\u06F0' && chars[i] <= '\u06F9')
                    chars[i] = (char)(chars[i] - '\u06F0' + '0');
                else if (chars[i] >= '\u0660' && chars[i] <= '\u0669')
                    chars[i] = (char)(chars[i] - '\u0660' + '0');
            }
            return new string(chars);
        }

        public static string NormalizeDate(string? input)
        {
            var value = ToEnglishDigits(input).Replace('-', '/').Trim();
            if (string.IsNullOrEmpty(value)) return string.Empty;
            var parts = value.Split('/', StringSplitOptions.RemoveEmptyEntries);
            if (parts.Length != 3) return value;
            if (!int.TryParse(parts[0], out var year) ||
                !int.TryParse(parts[1], out var month) ||
                !int.TryParse(parts[2], out var day))
                return value;
            return $"{year:0000}/{month:00}/{day:00}";
        }

        public static bool TryParseDate(string? input, out DateTime date)
        {
            date = default;
            var value = NormalizeDate(input);
            var parts = value.Split('/');
            if (parts.Length != 3) return false;
            if (!int.TryParse(parts[0], out var year) ||
                !int.TryParse(parts[1], out var month) ||
                !int.TryParse(parts[2], out var day))
                return false;
            try
            {
                date = new PersianCalendar().ToDateTime(year, month, day, 0, 0, 0, 0);
                return true;
            }
            catch
            {
                return false;
            }
        }

        public static int DaysFromToday(string? persianDate)
        {
            if (!TryParseDate(persianDate, out var date)) return 0;
            return (date.Date - DateTime.Today).Days;
        }
    }
}
