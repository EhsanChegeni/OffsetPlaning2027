namespace OffsetPlaning.Domain.Interfaces
{
    public interface IRoleRepository
    {
        Task<IReadOnlyList<Dto.Role.ListDto>?> List();
        Task<IReadOnlyList<Dto.Role.ListAdminDto>?> ListAdmin();
        Task<Dto.ResultDto> Add(Dto.Role.AddDto? role);
        Task<Dto.Role.GetDto?> Get(string? roleId);
        Task<Dto.MessageDto> Update(Dto.Role.GetDto? role);
        Task<Dto.MessageDto> Delete(string? roleId);
    }
}
