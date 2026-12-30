namespace OffsetPlaning.Services.Notifications
{
    /// <summary>یک پیام شناور (Toast) که در قالب نمایش داده می‌شود.</summary>
    public sealed record ToastMessage(string Type, string Title, string Text);

    /// <summary>
    /// سرویس پیام‌های شناور برنامه، مشابه ToastService پروژهٔ Auth.
    /// در Blazor Server به‌جای TempData، پیام‌ها در صف نگه داشته می‌شوند و
    /// کامپوننت ToastHost آن‌ها را با رویداد OnChanged نمایش می‌دهد.
    /// </summary>
    public interface IToastService
    {
        void Success(string text, string? title = null);
        void Info(string text, string? title = null);
        void Warning(string text, string? title = null);
        void Error(string text, string? title = null);

        /// <summary>پیام‌های در انتظار را برمی‌گرداند و از صف پاک می‌کند.</summary>
        IReadOnlyList<ToastMessage> Read();

        event Action? OnChanged;
    }

    public sealed class ToastService : IToastService
    {
        private readonly List<ToastMessage> _pending = new();
        private readonly object _gate = new();

        public event Action? OnChanged;

        public void Success(string text, string? title = null) => Add("success", title ?? "انجام شد", text);

        public void Info(string text, string? title = null) => Add("info", title ?? "اطلاع", text);

        public void Warning(string text, string? title = null) => Add("warning", title ?? "هشدار", text);

        public void Error(string text, string? title = null) => Add("danger", title ?? "خطا", text);

        public IReadOnlyList<ToastMessage> Read()
        {
            lock (_gate)
            {
                if (_pending.Count == 0) return Array.Empty<ToastMessage>();
                var items = _pending.ToArray();
                _pending.Clear();
                return items;
            }
        }

        private void Add(string type, string title, string text)
        {
            if (string.IsNullOrWhiteSpace(text)) return;
            lock (_gate)
            {
                _pending.Add(new ToastMessage(type, title, text));
            }
            OnChanged?.Invoke();
        }
    }
}
