using MediatR;
using OffsetPlaning.Dto.Admin;

namespace OffsetPlaning.Application.Services.Admin.Queries
{
    public class ListQuery : IRequest<IReadOnlyList<Dto.Admin.ListDto>?>
    {
        public Dto.Admin.ListParameter? Parameter { get; set; }

        public ListQuery(ListParameter? parameter)
        {
            Parameter = parameter;
        }
    }
}
