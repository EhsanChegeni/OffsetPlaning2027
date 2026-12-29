using MediatR;

namespace OffsetPlaning.Application.Services.Role.Queries
{
    public class GetQuery : IRequest<Dto.Role.GetDto?>
    {
        public string? RoleId { get; set; }

        public GetQuery(string? roleId)
        {
            RoleId = roleId;
        }
    }
}
