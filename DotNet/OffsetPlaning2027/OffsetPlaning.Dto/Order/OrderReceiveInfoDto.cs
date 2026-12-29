namespace OffsetPlaning.Dto.Order
{
    /// <summary>اطلاعات کامل پنجرهٔ دریافت سفارش (سربرگ + ردیف‌ها).</summary>
    public class OrderReceiveInfoDto
    {
        public OrderReceiveHeaderDto Header { get; set; } = new();
        public List<OrderReceiveItemDto> Items { get; set; } = new();
    }
}
