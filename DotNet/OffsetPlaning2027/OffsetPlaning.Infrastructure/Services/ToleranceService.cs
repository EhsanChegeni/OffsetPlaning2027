using Dapper;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Infrastructure.Persistence.Dapper;

namespace OffsetPlaning.Infrastructure.Services
{
    public class ToleranceService : IToleranceService
    {
        private readonly DapperContext _dapperContext;

        public ToleranceService(DapperContext dapperContext)
        {
            _dapperContext = dapperContext;
        }

        public async Task<decimal> GetAllowToleranceAsync(int customerId, int sheetQty, int haveUV)
        {
            using var connection = _dapperContext.CreateConnection();
            const string sql = @"
SELECT CAST(dbo.fn_GetAllowTolerance(@CustomerId, @OrderQty, @HaveUV) AS DECIMAL(5, 1))";
            return await connection.ExecuteScalarAsync<decimal>(sql, new
            {
                CustomerId = customerId,
                OrderQty = sheetQty,
                HaveUV = haveUV
            });
        }

        public int GetSheetQty(decimal netQty, decimal? mouldNo)
        {
            var divisor = mouldNo.GetValueOrDefault() == 0m ? 1m : mouldNo!.Value;
            return (int)(netQty / divisor);
        }

        public decimal GetFinalQty(decimal netQty, decimal allowTolerance)
        {
            return netQty * (1m + allowTolerance / 100m);
        }
    }
}
