using System.Data;
using Dapper;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto;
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
                    parameter.FilterItemnoFdesc
                },
                commandType: CommandType.StoredProcedure);
            var result = rows.ToList();
            foreach (var row in result)
            {
                row.RemainDays = PersianDateTime.DaysFromToday(row.IssuDate);
            }
            return result;
        }

        public async Task<OrderReceiveInfoDto?> GetReceiveInfo(int saleYear, int section, int docNumber)
        {
            using var connection = _dapperContext.CreateConnection();
            using var multi = await connection.QueryMultipleAsync(
                "dbo.Sp_OrderReceiveInfo",
                new
                {
                    SaleYear = saleYear,
                    Section = (short)section,
                    DocNumber = docNumber
                },
                commandType: CommandType.StoredProcedure);

            var header = await multi.ReadFirstOrDefaultAsync<OrderReceiveHeaderDto>();
            var items = (await multi.ReadAsync<OrderReceiveItemDto>()).ToList();
            if (header == null) return null;

            foreach (var item in items)
            {
                item.Selected = item.IsProduct;
            }

            return new OrderReceiveInfoDto
            {
                Header = header,
                Items = items
            };
        }

        public async Task<OrderReceiveResultDto> ReceiveOrder(int saleYear, int section, int docNumber, string receiveDate, string? productRows, string? userCode)
        {
            using var connection = _dapperContext.CreateConnection();
            using var multi = await connection.QueryMultipleAsync(
                "dbo.Sp_ReceiveOrder",
                new
                {
                    SaleYear = saleYear,
                    Section = (short)section,
                    DocNumber = docNumber,
                    ReceiveDate = receiveDate,
                    ProductRows = productRows,
                    UserCode = string.IsNullOrWhiteSpace(userCode) ? "6210" : userCode
                },
                commandType: CommandType.StoredProcedure);

            var result = await multi.ReadFirstOrDefaultAsync<OrderReceiveResultDto>();
            if (result == null)
            {
                return new OrderReceiveResultDto
                {
                    Status = 0,
                    Message = "پاسخی از سرور دریافت نشد."
                };
            }

            result.Steps = (await multi.ReadAsync<OrderReceiveStepDto>()).ToList();
            return result;
        }

        public async Task<MessageDto> RemoveReceive(int saleYear, int section, int docNumber)
        {
            using var connection = _dapperContext.CreateConnection();
            var result = await connection.QueryFirstOrDefaultAsync<OrderReceiveResultDto>(
                "dbo.Sp_RemoveOrderReceive",
                new
                {
                    SaleYear = saleYear,
                    Section = (short)section,
                    DocNumber = docNumber
                },
                commandType: CommandType.StoredProcedure);

            if (result == null)
            {
                return new MessageDto("پاسخی از سرور دریافت نشد.");
            }

            return new MessageDto(
                result.Status == 1 ? MessageStatus.success : MessageStatus.danger,
                result.Message ?? (result.Status == 1 ? "دریافت سفارش حذف گردید." : "خطا در حذف دریافت سفارش."));
        }
    }
}
