namespace OffsetPlaning.Dto.Order
{
    public class OrderReceiveInfoDto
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
        public List<OrderReceiveItemDto> Items { get; set; } = new();
    }

    public class OrderReceiveItemDto
    {
        public int Seq { get; set; }
        public int OrderRow { get; set; }
        public string? ProductId { get; set; }
        public string? ProductName { get; set; }
        public decimal Quantity { get; set; }
        public decimal? UnitPrice { get; set; }
        public bool IsProduct { get; set; }
        public int Store { get; set; }
        public decimal? MouldNo { get; set; }
        public decimal AdaptQty { get; set; }
        public decimal AllowTolerance { get; set; }
        public decimal ToleranceQty { get; set; }
        public double? LengthSheet { get; set; }
        public double? WidthSheet { get; set; }
        public int? ColorQty { get; set; }
        public string? PrintCartNo { get; set; }
        public string? IdPrint { get; set; }
    }

    public class OrderReceiveResultDto
    {
        public int Status { get; set; }
        public string? Message { get; set; }
        public List<OrderTechStepDto> Steps { get; set; } = new();
    }

    public class OrderTechStepDto
    {
        public string? ItemProd { get; set; }
        public string? ProductName { get; set; }
        public int Priority { get; set; }
        public int ProductProcessId { get; set; }
        public string? StepName { get; set; }
        public string? ProcessName { get; set; }
        public string? MachineId { get; set; }
        public int Version { get; set; }
    }

    public class OrderActionMessageDto
    {
        public int Status { get; set; }
        public string? Message { get; set; }
    }
}
