using Dapper;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto;
using OffsetPlaning.Dto.Role;
using OffsetPlaning.Infrastructure.Helpers;
using OffsetPlaning.Infrastructure.Persistence.Dapper;

namespace OffsetPlaning.Infrastructure.Repositories
{
    public class RoleRepository : IRoleRepository
    {
        private readonly DapperContext _dapperContext;

        public RoleRepository(DapperContext dapperContext)
        {
            _dapperContext = dapperContext;
        }

        public async Task<IReadOnlyList<ListDto>?> List()
        {
            using var connection = _dapperContext.CreateConnection();
            const string sql = @"
SELECT RoleId, Description
FROM dbo.Role
WHERE Active = 1
ORDER BY RoleId";
            var rows = await connection.QueryAsync<ListDto>(sql);
            return rows.ToList();
        }

        public async Task<IReadOnlyList<ListAdminDto>?> ListAdmin()
        {
            using var connection = _dapperContext.CreateConnection();
            const string sql = @"
SELECT RoleId, Description, CreateDateShow, Active
FROM dbo.Role
ORDER BY RoleId";
            var rows = await connection.QueryAsync<ListAdminDto>(sql);
            return rows.ToList();
        }

        public async Task<ResultDto> Add(AddDto? role)
        {
            if (role == null) return new ResultDto("اطلاعات خالی است");
            using var connection = _dapperContext.CreateConnection();
            if (await connection.ExecuteScalarAsync<int>(
                    "SELECT COUNT(1) FROM dbo.Role WHERE RoleId = @RoleId",
                    new { role.RoleId }) > 0)
                return new ResultDto("نقش تکراری است");
            const string sql = @"
INSERT INTO dbo.Role (RoleId, Description, CreateDate, CreateDateShow, Active)
VALUES (@RoleId, @Description, GETDATE(), @CreateDateShow, @Active)";
            await connection.ExecuteAsync(sql, new
            {
                RoleId = role.RoleId ?? string.Empty,
                role.Description,
                CreateDateShow = PersianDateTime.GetDateTime(),
                role.Active
            });
            return new ResultDto(true, "اضافه شد", role.RoleId);
        }

        public async Task<GetDto?> Get(string? roleId)
        {
            if (string.IsNullOrEmpty(roleId)) return null;
            using var connection = _dapperContext.CreateConnection();
            const string sql = @"
SELECT RoleId, Description, CreateDateShow, Active
FROM dbo.Role
WHERE RoleId = @RoleId";
            return await connection.QuerySingleOrDefaultAsync<GetDto>(sql, new { RoleId = roleId });
        }

        public async Task<MessageDto> Update(GetDto? role)
        {
            if (role == null) return new MessageDto("اطلاعات خالی است");
            using var connection = _dapperContext.CreateConnection();
            const string sql = @"
UPDATE dbo.Role
SET Active = @Active, Description = @Description
WHERE RoleId = @RoleId";
            var affected = await connection.ExecuteAsync(sql, new
            {
                RoleId = role.RoleId ?? string.Empty,
                role.Active,
                role.Description
            });
            if (affected == 0) return new MessageDto("نقش پیدا نشد");
            return new MessageDto(MessageStatus.success, "به روز شد");
        }

        public async Task<MessageDto> Delete(string? roleId)
        {
            if (string.IsNullOrEmpty(roleId)) return new MessageDto("شناسه نقش خالی است");
            using var connection = _dapperContext.CreateConnection();
            connection.Open();
            using var transaction = connection.BeginTransaction();
            try
            {
                await connection.ExecuteAsync(
                    "DELETE FROM dbo.RoleAction WHERE RoleId = @RoleId",
                    new { RoleId = roleId }, transaction);
                var affected = await connection.ExecuteAsync(
                    "DELETE FROM dbo.Role WHERE RoleId = @RoleId",
                    new { RoleId = roleId }, transaction);
                if (affected == 0)
                {
                    transaction.Rollback();
                    return new MessageDto("نقش پیدا نشد");
                }
                transaction.Commit();
            }
            catch (Exception e)
            {
                transaction.Rollback();
                return new MessageDto("خطا در حذف : " + e.Message);
            }
            return new MessageDto(MessageStatus.success, "حذف شد");
        }
    }
}
