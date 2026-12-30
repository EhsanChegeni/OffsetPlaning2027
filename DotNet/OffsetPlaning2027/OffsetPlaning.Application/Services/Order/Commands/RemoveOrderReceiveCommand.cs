using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.Order;

namespace OffsetPlaning.Application.Services.Order.Commands
{
    public class RemoveOrderReceiveCommand : IRequest<OrderActionMessageDto>
    {
        public int SaleYear { get; set; }
        public int Section { get; set; }
        public int DocNumber { get; set; }

        public RemoveOrderReceiveCommand(int saleYear, int section, int docNumber)
        {
            SaleYear = saleYear;
            Section = section;
            DocNumber = docNumber;
        }
    }

    public class RemoveOrderReceiveCommandHandler : IRequestHandler<RemoveOrderReceiveCommand, OrderActionMessageDto>
    {
        private readonly IOrderRepository _repository;

        public RemoveOrderReceiveCommandHandler(IOrderRepository repository)
        {
            _repository = repository;
        }

        public async Task<OrderActionMessageDto> Handle(RemoveOrderReceiveCommand request, CancellationToken cancellationToken)
        {
            return await _repository.RemoveOrderReceive(request.SaleYear, request.Section, request.DocNumber);
        }
    }
}
