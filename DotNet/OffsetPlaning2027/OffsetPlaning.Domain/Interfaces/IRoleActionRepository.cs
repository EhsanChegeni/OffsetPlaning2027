namespace OffsetPlaning.Domain.Interfaces
{
    public interface IRoleActionRepository
    {
        Task<bool> GetAllowRole(string? roleId, string? actionId);
        Task<List<Dto.RoleAction.SpRoleActionsDto>?> SpRoleActions(string? roleId);
        Task<Dto.MessageDto> Update(string? roleId, List<Dto.RoleAction.SpRoleActionsDto>? actions);
    }
}
