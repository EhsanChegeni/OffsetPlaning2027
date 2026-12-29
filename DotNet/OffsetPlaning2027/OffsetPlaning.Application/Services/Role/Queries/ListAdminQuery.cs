using MediatR;

namespace OffsetPlaning.Application.Services.Role.Queries
{
    public class ListAdminQuery : IRequest<IReadOnlyList<Dto.Role.ListAdminDto>?>
    {
        public ListAdminQuery()
        {
        }
    }
}
