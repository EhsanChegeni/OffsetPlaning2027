using OffsetPlaning.Dto;
using OffsetPlaning.Dto.Admin;

namespace OffsetPlaning.Domain.Interfaces
{
    public interface IAdminRepository
    {
        Task<Dto.Admin.GetDto?> GetByUsername(string? username);
        Task<IReadOnlyList<ListDto>?> List(ListParameter? parameter);
        Task<ResultDto> Add(AddDto? admin);
        Task<GetAdminDto?> GetAdmin(int? adminId);
        Task<ResultDto> Update(GetAdminDto? admin);
    }
}
