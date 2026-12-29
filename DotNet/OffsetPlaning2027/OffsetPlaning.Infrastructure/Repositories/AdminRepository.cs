using System.Data;
using Dapper;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto;
using OffsetPlaning.Dto.Admin;
using OffsetPlaning.Infrastructure.Helpers;
using OffsetPlaning.Infrastructure.Persistence.Dapper;

namespace OffsetPlaning.Infrastructure.Repositories
{
    public class AdminRepository : IAdminRepository
    {
        private readonly DapperContext _dapperContext;

        public AdminRepository(DapperContext dapperContext)
        {
            _dapperContext = dapperContext;
        }

        public async Task<GetDto?> GetByUsername(string? username)
        {
            if (string.IsNullOrWhiteSpace(username)) return null;
            using var connection = _dapperContext.CreateConnection();
            const string sql = @"
SELECT AdminId, RoleId, Username, Password, Name, Lastname, Active
FROM dbo.Admin
WHERE Username = @Username";
            return await connection.QuerySingleOrDefaultAsync<GetDto>(sql, new { Username = username });
        }

        public async Task<IReadOnlyList<ListDto>?> List(ListParameter? parameter)
        {
            if (parameter == null) return null;
            using var connection = _dapperContext.CreateConnection();
            const string sql = @"
SELECT AdminId, RoleId, Username, Name, Lastname, Mobile, EnterDateShow, Active,
       COUNT(*) OVER() AS TotalItem
FROM dbo.Admin
WHERE (@Active = 2 OR (@Active = 1 AND Active = 1) OR (@Active = 0 AND Active = 0))
  AND (@Name IS NULL OR Name LIKE N'%' + @Name + N'%' OR Lastname LIKE N'%' + @Name + N'%')
  AND (@Username IS NULL OR Username LIKE N'%' + @Username + N'%')
ORDER BY AdminId
OFFSET @CurrentRow ROWS FETCH NEXT @PageSize ROWS ONLY";
            var rows = await connection.QueryAsync<ListDto>(sql, new
            {
                parameter.Active,
                parameter.CurrentRow,
                parameter.PageSize,
                Name = string.IsNullOrWhiteSpace(parameter.Name) ? null : parameter.Name,
                Username = string.IsNullOrWhiteSpace(parameter.Username) ? null : parameter.Username
            });
            return rows.ToList();
        }

        public async Task<ResultDto> Add(AddDto? admin)
        {
            if (admin == null) return new ResultDto("اطلاعات خالی است");
            if (!int.TryParse(admin.Username, out int idPersonel))
                return new ResultDto("شماره پرسنلی صحیح نیست");
            using var connection = _dapperContext.CreateConnection();
            if (await connection.ExecuteScalarAsync<int>(
                    "SELECT COUNT(1) FROM dbo.Admin WHERE Username = @Username",
                    new { admin.Username }) > 0)
                return new ResultDto("شماره پرسنلی تکراری است");
            var personel = await SpGetErpUser(idPersonel);
            if (personel == null)
                return new ResultDto("کاربر در اطلاعات پرسنلی پیدا نشد");
            const string sql = @"
INSERT INTO dbo.Admin (AdminId, RoleId, Username, Password, Name, Lastname, Mobile, EnterDate, EnterDateShow, Active)
VALUES (@AdminId, @RoleId, @Username, @Password, @Name, @Lastname, @Mobile, @EnterDate, @EnterDateShow, @Active)";
            await connection.ExecuteAsync(sql, new
            {
                AdminId = idPersonel,
                RoleId = admin.RoleId ?? string.Empty,
                admin.Username,
                Password = admin.Password ?? string.Empty,
                Name = personel.FirstName ?? string.Empty,
                Lastname = personel.LastName ?? string.Empty,
                Mobile = (string?)null,
                EnterDate = DateTime.Now,
                EnterDateShow = PersianDateTime.GetDateTime(),
                Active = true
            });
            return new ResultDto(true, "اضافه شد", idPersonel);
        }

        public async Task<GetAdminDto?> GetAdmin(int? adminId)
        {
            if (!adminId.HasValue) return null;
            using var connection = _dapperContext.CreateConnection();
            const string sql = @"
SELECT AdminId, RoleId, Username, Password, Name, Lastname, Mobile, EnterDateShow, Active
FROM dbo.Admin
WHERE AdminId = @AdminId";
            return await connection.QuerySingleOrDefaultAsync<GetAdminDto>(sql, new { AdminId = adminId });
        }

        public async Task<ResultDto> Update(GetAdminDto? admin)
        {
            if (admin == null) return new ResultDto("اطلاعات خالی است");
            using var connection = _dapperContext.CreateConnection();
            var oldAdmin = await connection.QuerySingleOrDefaultAsync<int?>(
                "SELECT AdminId FROM dbo.Admin WHERE AdminId = @AdminId", new { admin.AdminId });
            if (!oldAdmin.HasValue) return new ResultDto("کاربری پیدا نشد");
            const string sql = @"
UPDATE dbo.Admin
SET Active = @Active,
    Mobile = @Mobile,
    RoleId = @RoleId,
    Username = @Username,
    Password = CASE WHEN @NewPassword IS NULL OR @NewPassword = N'' THEN Password ELSE @NewPassword END,
    Lastname = @Lastname
WHERE AdminId = @AdminId";
            await connection.ExecuteAsync(sql, new
            {
                admin.AdminId,
                admin.Active,
                admin.Mobile,
                RoleId = admin.RoleId ?? string.Empty,
                admin.Username,
                admin.NewPassword,
                Lastname = admin.Lastname ?? string.Empty
            });
            return new ResultDto(true, "به روز شد");
        }

        public async Task<SpGetErpUsersDto?> SpGetErpUser(int? userId)
        {
            if (!userId.HasValue) return null;
            using var connection = _dapperContext.CreateConnection();
            var result = await connection.QueryAsync<SpGetErpUsersDto>(
                "Sp_GetErpUser",
                new { UserId = userId },
                commandType: CommandType.StoredProcedure);
            return result.FirstOrDefault();
        }
    }
}
