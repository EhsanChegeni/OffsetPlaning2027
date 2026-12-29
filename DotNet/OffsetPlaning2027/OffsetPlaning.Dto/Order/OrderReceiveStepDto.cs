namespace OffsetPlaning.Dto.Order
{
    /// <summary>مرحلهٔ تکنولوژی ساخت ایجادشده در دریافت سفارش (خروجی دوم Sp_ReceiveOrder).</summary>
    public class OrderReceiveStepDto
    {
        public string? ItemProd { get; set; }
        public string? ProductName { get; set; }
        public int Priority { get; set; }
        public int ProductProcessId { get; set; }
        public string? StepName { get; set; }
        public string? ProcessName { get; set; }
        public string? MachineId { get; set; }
        public int NextProductProcessId { get; set; }
        public short Version { get; set; }
    }
}
