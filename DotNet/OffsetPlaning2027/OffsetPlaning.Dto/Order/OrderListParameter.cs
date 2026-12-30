namespace OffsetPlaning.Dto.Order
{
    public class OrderListParameter
    {
        public int SaleYear { get; set; }
        public int Section { get; set; } = 2;
        public string? StartDate { get; set; }
        public string? EndDate { get; set; }
        public int CurrentRow { get; set; } = 0;
        public int PageSize { get; set; } = Setting.Pager.Global;

        /// <summary>ستون مرتب‌سازی: DocNumber، ItemNo، ItemnoFdesc یا RemainDays. خالی یعنی ترتیب پیش‌فرض.</summary>
        public string? SortColumn { get; set; }

        /// <summary>جهت مرتب‌سازی: asc یا desc.</summary>
        public string SortDirection { get; set; } = "asc";

        /// <summary>فیلتر «شامل باشد» روی شماره سفارش.</summary>
        public string? FilterDocNumber { get; set; }

        /// <summary>فیلتر «شامل باشد» روی کد محصول.</summary>
        public string? FilterItemNo { get; set; }

        /// <summary>فیلتر «شامل باشد» روی شرح سفارش.</summary>
        public string? FilterItemnoFdesc { get; set; }

        /// <summary>فیلتر وضعیت: closed، scheduled، mto، approved، new. خالی یعنی همه.</summary>
        public string? FilterStatus { get; set; }
    }
}
