namespace OffsetPlaning.Dto.Order
{
    /// <summary>سربرگ سفارش برای پنجرهٔ دریافت سفارش (خروجی Sp_OrderReceiveInfo).</summary>
    public class OrderReceiveHeaderDto
    {
        public int SaleYear { get; set; }
        public int Section { get; set; }
        public int DocNumber { get; set; }
        public string? DocDate { get; set; }
        public string? IssuDate { get; set; }
        public int CustomerId { get; set; }
        public string? CustomerName { get; set; }
        public int? ContractNo { get; set; }
        public int Store { get; set; }
        public decimal TotalQty { get; set; }
    }
}
