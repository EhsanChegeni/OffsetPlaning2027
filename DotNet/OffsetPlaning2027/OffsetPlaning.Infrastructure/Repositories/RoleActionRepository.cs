using System.Data;
using Dapper;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto;
using OffsetPlaning.Dto.RoleAction;
using OffsetPlaning.Infrastructure.Persistence.Dapper;

namespace OffsetPlaning.Infrastructure.Repositories
{
    public class RoleActionRepository : IRoleActionRepository
    {
        private readonly DapperContext _dapperContext;

        public RoleActionRepository(DapperContext dapperContext)
        {
            _dapperContext = dapperContext;
        }

        public async Task<bool> GetAllowRole(string? roleId, string? actionId)
        {
            if (string.IsNullOrEmpty(roleId) || string.IsNullOrEmpty(actionId)) return false;
            using var connection = _dapperContext.CreateConnection();
            var result = await connection.QueryAsync<int>(
                "Sp_GetAllowRoleAction",
                new { RoleId = roleId, ActionId = actionId },
                commandType: CommandType.StoredProcedure);
            return result.FirstOrDefault() > 0;
        }

        public async Task<List<SpRoleActionsDto>?> SpRoleActions(string? roleId)
        {
            if (string.IsNullOrEmpty(roleId)) return null;
            using var connection = _dapperContext.CreateConnection();
            var result = await connection.QueryAsync<SpRoleActionsDto>(
                "SP_RoleActions",
                new { RoleId = roleId },
                commandType: CommandType.StoredProcedure);
            return result.ToList();
        }

        public async Task<MessageDto> Update(string? roleId, List<SpRoleActionsDto>? actions)
        {
            if (string.IsNullOrEmpty(roleId)) return new MessageDto("شناسه نقش خالی است");
            using var connection = _dapperContext.CreateConnection();
            connection.Open();
            using var transaction = connection.BeginTransaction();
            await connection.ExecuteAsync(
                "DELETE FROM dbo.RoleAction WHERE RoleId = @RoleId",
                new { RoleId = roleId }, transaction);
            if (actions != null && actions.Any())
            {
                await connection.ExecuteAsync(
                    "INSERT INTO dbo.RoleAction (RoleId, ActionId) VALUES (@RoleId, @ActionId)",
                    actions.Select(a => new { RoleId = roleId, a.ActionId }),
                    transaction);
            }
            transaction.Commit();
            return new MessageDto(MessageStatus.success, "به روز شد");
        }
    }
}
