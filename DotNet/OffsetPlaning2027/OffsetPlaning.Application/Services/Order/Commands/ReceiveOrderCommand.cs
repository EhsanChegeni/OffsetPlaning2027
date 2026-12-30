using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.Order;

namespace OffsetPlaning.Application.Services.Order.Commands
{
    public class ReceiveOrderCommand : IRequest<OrderReceiveResultDto>
    {
        public int SaleYear { get; set; }
        public int Section { get; set; }
        public int DocNumber { get; set; }
        public string ReceiveDate { get; set; } = string.Empty;
        public string? ProductRows { get; set; }

        public ReceiveOrderCommand(int saleYear, int section, int docNumber, string receiveDate, string? productRows)
        {
            SaleYear = saleYear;
            Section = section;
            DocNumber = docNumber;
            ReceiveDate = receiveDate;
            ProductRows = productRows;
        }
    }

    public class ReceiveOrderCommandHandler : IRequestHandler<ReceiveOrderCommand, OrderReceiveResultDto>
    {
        private readonly IOrderRepository _repository;

        public ReceiveOrderCommandHandler(IOrderRepository repository)
        {
            _repository = repository;
        }

        public async Task<OrderReceiveResultDto> Handle(ReceiveOrderCommand request, CancellationToken cancellationToken)
        {
            return await _repository.ReceiveOrder(request.SaleYear, request.Section, request.DocNumber,
                request.ReceiveDate, request.ProductRows);
        }
    }
}
