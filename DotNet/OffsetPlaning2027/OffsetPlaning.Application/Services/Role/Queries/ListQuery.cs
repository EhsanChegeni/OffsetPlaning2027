using MediatR;

namespace OffsetPlaning.Application.Services.Role.Queries
{
    public class ListQuery : IRequest<IReadOnlyList<Dto.Role.ListDto>?>
    {
        public ListQuery()
        {
        }
    }
}
