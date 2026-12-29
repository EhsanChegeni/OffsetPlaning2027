namespace OffsetPlaning.Dto.Order
{
    /// <summary>ردیف سفارش در پنجرهٔ دریافت سفارش (خروجی Sp_OrderReceiveInfo).</summary>
    public class OrderReceiveItemDto
    {
        public int Seq { get; set; }
        public int OrderRow { get; set; }
        public string? ProductId { get; set; }
        public string? ProductName { get; set; }
        public decimal Quantity { get; set; }
        public bool IsProduct { get; set; }
        public int Store { get; set; }
        /// <summary>مونتاژ محاسبه‌شده (MouldNoMakus × MouldNo/NesbatBoresh).</summary>
        public decimal? MouldNo { get; set; }
        /// <summary>تعداد تعدیل از vw_ERP_OrderAdaptations.</summary>
        public decimal AdaptQty { get; set; }
        /// <summary>درصد تلورانس تولید از PlanOffsetBuildToleranceTemporary.</summary>
        public decimal AllowTolerance { get; set; }
        /// <summary>تیراژ مجاز با تلورانس: (تیراژ + تعدیل) × (1 + درصد تلورانس/100).</summary>
        public decimal ToleranceQty { get; set; }
        public double? LengthSheet { get; set; }
        public double? WidthSheet { get; set; }
        public int? ColorQty { get; set; }
        public string? PrintCartNo { get; set; }
        public string? IdPrint { get; set; }

        /// <summary>انتخاب کاربر برای ساخت تکنولوژی ساخت (پیش‌فرض از IsProduct).</summary>
        public bool Selected { get; set; }
    }
}
