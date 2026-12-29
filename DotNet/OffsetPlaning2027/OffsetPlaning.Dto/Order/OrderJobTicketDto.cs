namespace OffsetPlaning.Dto.Order
{
    /// <summary>داده‌های برگه کار سفارشنامه (پرینت سفارشنامه) مطابق frmJobTicket افست.</summary>
    public class OrderJobTicketDto
    {
        public int SaleYear { get; set; }
        public int DocNumber { get; set; }
        public int DocRow { get; set; }
        public string? DocDate { get; set; }
        public int Customer { get; set; }
        public string? ItemNo { get; set; }
        public decimal TotalQty { get; set; }
        public int OrderNo { get; set; }
        public int OrderRow { get; set; }
        public int RqstNo { get; set; }
        public decimal AdaptQty { get; set; }
        public string? OrderDate { get; set; }
        public string? ProductName { get; set; }
        public string? QalebNo { get; set; }
        public string? PrintCartNo { get; set; }
        public string? DesignPackageNo { get; set; }
        public double? MapNo { get; set; }
        public string? PackageType { get; set; }
        public string? MoghvaBrand { get; set; }
        public double? PackageQty { get; set; }
        public double? PaletQty { get; set; }
        public double? LengthSheet { get; set; }
        public double? WidthSheet { get; set; }
        public decimal? MouldNo { get; set; }
        public decimal? BargQty { get; set; }
        public decimal? NesbatBoresh { get; set; }
        public decimal? TirajMachine { get; set; }
        public int? MouldNoMakus { get; set; }
        public decimal? BottomDoorSize { get; set; }
        public decimal? HeightLineSize { get; set; }
        public decimal? Edgesheet { get; set; }
        public double? ingratFact { get; set; }
        public string? CustomerName { get; set; }
        public string? IssuDate { get; set; }
        public string? AdersIssu { get; set; }
        public string? Nezarat { get; set; }
        public string? BillNo { get; set; }
        public double? VendorSite { get; set; }
        public string? MaterialNo { get; set; }
        public string? OrganNo { get; set; }
        public string? StatusProduct { get; set; }
        public string? MoghvaMasrafi { get; set; }
        public string? Chapkhane { get; set; }
        public int? Geramaj { get; set; }
        public decimal? UpColor { get; set; }
        public decimal? DownColor { get; set; }
        public bool Varnished { get; set; }
        public bool Lithography { get; set; }
        public bool FittingBox { get; set; }
        public bool Gold { get; set; }
        public bool silver { get; set; }
        public bool LocalVarnished { get; set; }
        public bool DiCut { get; set; }
        public bool uv { get; set; }
        public bool LocalUV { get; set; }
        public bool Cellophane { get; set; }
        public bool Windowich { get; set; }
        public bool QalebSazi { get; set; }
        public bool OutstandingDiCut { get; set; }
        public string? JoinType { get; set; }
        public string? Color1 { get; set; }
        public string? Color2 { get; set; }
        public string? Color3 { get; set; }
        public string? Color4 { get; set; }
        public string? Color5 { get; set; }
        public string? Color6 { get; set; }
    }
}
