using System.Data;
using Dapper;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.Order;
using OffsetPlaning.Infrastructure.Helpers;
using OffsetPlaning.Infrastructure.Persistence.Dapper;

namespace OffsetPlaning.Infrastructure.Repositories
{
    public class OrderRepository : IOrderRepository
    {
        private readonly DapperContext _dapperContext;

        public OrderRepository(DapperContext dapperContext)
        {
            _dapperContext = dapperContext;
        }

        public async Task<int> GetDefaultSaleYear()
        {
            using var connection = _dapperContext.CreateConnection();
            const string sql = @"
SELECT CAST(MAX(PlanYear) AS INT)
FROM dbo.PlanPeriod
WHERE Section = 2 AND Active = 1";
            var year = await connection.ExecuteScalarAsync<int?>(sql);
            return year ?? DateTime.Now.Year;
        }

        public async Task<int> GetDailySheet(int saleYear, int section, string date)
        {
            using var connection = _dapperContext.CreateConnection();
            return await connection.ExecuteScalarAsync<int>(
                "dbo.Sp_OrderDailySheet",
                new { SaleYear = saleYear, Section = section, Date = date },
                commandType: CommandType.StoredProcedure);
        }

        public async Task<OrderJobTicketDto?> GetJobTicket(int saleYear, int docNumber, string itemNo)
        {
            using var connection = _dapperContext.CreateConnection();
            return await connection.QueryFirstOrDefaultAsync<OrderJobTicketDto>(
                "dbo.Sp_OrderJobTicket",
                new { SaleYear = saleYear, DocNumber = docNumber, ItemNo = itemNo },
                commandType: CommandType.StoredProcedure);
        }

        public async Task<OrderReceiveInfoDto?> GetReceiveInfo(int saleYear, int section, int docNumber)
        {
            using var connection = _dapperContext.CreateConnection();
            using var multi = await connection.QueryMultipleAsync(
                "dbo.Sp_OrderReceiveInfo",
                new { SaleYear = saleYear, Section = section, DocNumber = docNumber },
                commandType: CommandType.StoredProcedure);
            var info = await multi.ReadFirstOrDefaultAsync<OrderReceiveInfoDto>();
            if (info == null) return null;
            info.Items = (await multi.ReadAsync<OrderReceiveItemDto>()).ToList();
            return info;
        }

        public async Task<OrderReceiveResultDto> ReceiveOrder(int saleYear, int section, int docNumber, string receiveDate, string? productRows)
        {
            using var connection = _dapperContext.CreateConnection();
            using var multi = await connection.QueryMultipleAsync(
                "dbo.Sp_ReceiveOrder",
                new
                {
                    SaleYear = saleYear,
                    Section = section,
                    DocNumber = docNumber,
                    ReceiveDate = receiveDate,
                    ProductRows = string.IsNullOrWhiteSpace(productRows) ? null : productRows
                },
                commandType: CommandType.StoredProcedure);
            var result = await multi.ReadFirstOrDefaultAsync<OrderReceiveResultDto>()
                ?? new OrderReceiveResultDto { Status = 0, Message = "خطا در دریافت پاسخ سرور" };
            try
            {
                result.Steps = (await multi.ReadAsync<OrderTechStepDto>()).ToList();
            }
            catch
            {
                result.Steps = new();
            }
            return result;
        }

        public async Task<OrderActionMessageDto> RemoveOrderReceive(int saleYear, int section, int docNumber)
        {
            using var connection = _dapperContext.CreateConnection();
            var result = await connection.QueryFirstOrDefaultAsync<OrderActionMessageDto>(
                "dbo.Sp_RemoveOrderReceive",
                new { SaleYear = saleYear, Section = section, DocNumber = docNumber },
                commandType: CommandType.StoredProcedure);
            return result ?? new OrderActionMessageDto { Status = 0, Message = "خطا در حذف دریافت سفارش" };
        }

        public async Task<IReadOnlyList<OrderListDto>?> List(OrderListParameter? parameter)
        {
            if (parameter == null) return null;
            using var connection = _dapperContext.CreateConnection();
            var rows = await connection.QueryAsync<OrderListDto>(
                "dbo.Sp_OrderList",
                new
                {
                    parameter.SaleYear,
                    parameter.Section,
                    parameter.StartDate,
                    parameter.EndDate,
                    parameter.CurrentRow,
                    parameter.PageSize,
                    parameter.SortColumn,
                    parameter.SortDirection,
                    parameter.FilterDocNumber,
                    parameter.FilterItemNo,
                    parameter.FilterItemnoFdesc,
                    parameter.FilterStatus
                },
                commandType: CommandType.StoredProcedure);
            var result = rows.ToList();
            foreach (var row in result)
            {
                row.RemainDays = PersianDateTime.DaysFromToday(row.IssuDate);
            }
            return result;
        }
    }
}
