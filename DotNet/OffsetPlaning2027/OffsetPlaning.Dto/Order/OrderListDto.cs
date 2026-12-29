namespace OffsetPlaning.Dto.Order
{
    public class OrderListDto
    {
        public int SaleYear { get; set; }
        public int Section { get; set; }
        public int Store { get; set; }
        public int DocType { get; set; }
        public int DocNumber { get; set; }
        public string? ItemnoFdesc { get; set; }
        public string? DocDate { get; set; }
        public string? ItemNo { get; set; }
        public decimal OrderQty { get; set; }
        public string? IssuDate { get; set; }
        public string? CustomerName { get; set; }
        public double? LengthSheet { get; set; }
        public double? WidthSheet { get; set; }
        public string? QalebNo { get; set; }
        public string? IdPrint { get; set; }
        public decimal MoghavaQty { get; set; }
        public int? ColorQty { get; set; }
        public decimal AdaptQty { get; set; }
        public decimal? MouldNo { get; set; }
        public int InvQty { get; set; }
        public string? ReceiveDate { get; set; }
        public bool Approved { get; set; }
        public bool MTOed { get; set; }
        public bool SCHed { get; set; }
        public int CloseValue { get; set; }
        public int RemainDays { get; set; }
        public int TotalItem { get; set; }
    }
}
