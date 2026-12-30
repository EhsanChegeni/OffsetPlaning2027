using OffsetPlaning.Dto.Technology;

namespace OffsetPlaning.Domain.Interfaces
{
    public interface ITechnologyRepository
    {
        Task<OrderTechnologyDto?> GetOrderTechnology(int saleYear, int section, int docNumber);
        Task<List<OrderTechnologyRowDto>> GetItemRows(string itemProd, int version, int section);
        Task<int> SaveItemTechnology(int saleYear, int section, int docNumber, string itemProd, IReadOnlyList<OrderTechnologyRowDto> rows);
        Task<bool> SetOrderItemVersion(int saleYear, int section, int docNumber, string itemProd, int version);
    }
}
