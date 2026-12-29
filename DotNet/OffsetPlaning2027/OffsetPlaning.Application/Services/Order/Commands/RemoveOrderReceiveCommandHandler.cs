using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto;

namespace OffsetPlaning.Application.Services.Order.Commands
{
    public class RemoveOrderReceiveCommandHandler : IRequestHandler<RemoveOrderReceiveCommand, MessageDto>
    {
        private readonly IOrderRepository _repository;

        public RemoveOrderReceiveCommandHandler(IOrderRepository repository)
        {
            _repository = repository;
        }

        public async Task<MessageDto> Handle(RemoveOrderReceiveCommand request, CancellationToken cancellationToken)
        {
            return await _repository.RemoveReceive(request.SaleYear, request.Section, request.DocNumber);
        }
    }
}
