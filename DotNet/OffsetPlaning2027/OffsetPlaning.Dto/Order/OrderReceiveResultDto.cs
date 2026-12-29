namespace OffsetPlaning.Dto.Order
{
    /// <summary>نتیجهٔ دریافت یا حذف دریافت سفارش (خروجی اول Sp_ReceiveOrder / Sp_RemoveOrderReceive).</summary>
    public class OrderReceiveResultDto
    {
        public int Status { get; set; }
        public string? Message { get; set; }
        public List<OrderReceiveStepDto> Steps { get; set; } = new();

        public bool Success => Status == 1;
    }
}
