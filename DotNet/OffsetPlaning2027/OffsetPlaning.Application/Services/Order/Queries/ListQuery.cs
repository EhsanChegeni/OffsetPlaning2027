using MediatR;
using OffsetPlaning.Dto.Order;

namespace OffsetPlaning.Application.Services.Order.Queries
{
    public class ListQuery : IRequest<IReadOnlyList<OrderListDto>?>
    {
        public OrderListParameter Parameter { get; set; }

        public ListQuery(OrderListParameter parameter)
        {
            Parameter = parameter;
        }
    }
}
