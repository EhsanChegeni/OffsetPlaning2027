namespace OffsetPlaning.Domain.Interfaces
{
    public interface IToleranceService
    {
        /// <summary>درصد تلورانس ساخت را از dbo.fn_GetAllowTolerance می‌خواند.</summary>
        Task<decimal> GetAllowToleranceAsync(int customerId, int sheetQty, int haveUV);

        /// <summary>تیراژ برگ = (تیراژ + تعدیل) / مونتاژ (مطابق WinForms: NetQty / MouldNo).</summary>
        int GetSheetQty(decimal netQty, decimal? mouldNo);

        /// <summary>تیراژ نهایی با تلورانس = تیراژ خالص × (1 + درصد تلورانس / 100).</summary>
        decimal GetFinalQty(decimal netQty, decimal allowTolerance);
    }
}
