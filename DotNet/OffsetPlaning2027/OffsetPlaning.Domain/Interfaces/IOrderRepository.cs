using OffsetPlaning.Dto;
using OffsetPlaning.Dto.Order;

namespace OffsetPlaning.Domain.Interfaces
{
    public interface IOrderRepository
    {
        Task<IReadOnlyList<OrderListDto>?> List(OrderListParameter? parameter);
        Task<int> GetDefaultSaleYear();
        Task<OrderJobTicketDto?> GetJobTicket(int saleYear, int docNumber, string itemNo);
        Task<int> GetDailySheet(int saleYear, int section, string date);
        Task<OrderReceiveInfoDto?> GetReceiveInfo(int saleYear, int section, int docNumber);
        Task<OrderReceiveResultDto> ReceiveOrder(int saleYear, int section, int docNumber, string receiveDate, string? productRows, string? userCode);
        Task<MessageDto> RemoveReceive(int saleYear, int section, int docNumber);
    }
}
