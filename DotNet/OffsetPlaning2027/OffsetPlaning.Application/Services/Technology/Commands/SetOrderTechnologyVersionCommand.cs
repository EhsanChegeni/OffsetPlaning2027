using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto;

namespace OffsetPlaning.Application.Services.Technology.Commands
{
    public class SetOrderTechnologyVersionCommand : IRequest<ResultDto>
    {
        public int SaleYear { get; set; }
        public int Section { get; set; }
        public int DocNumber { get; set; }
        public string ItemProd { get; set; } = string.Empty;
        public int Version { get; set; }

        public SetOrderTechnologyVersionCommand(int saleYear, int section, int docNumber, string itemProd, int version)
        {
            SaleYear = saleYear;
            Section = section;
            DocNumber = docNumber;
            ItemProd = itemProd;
            Version = version;
        }
    }

    public class SetOrderTechnologyVersionCommandHandler : IRequestHandler<SetOrderTechnologyVersionCommand, ResultDto>
    {
        private readonly ITechnologyRepository _repository;

        public SetOrderTechnologyVersionCommandHandler(ITechnologyRepository repository)
        {
            _repository = repository;
        }

        public async Task<ResultDto> Handle(SetOrderTechnologyVersionCommand request, CancellationToken cancellationToken)
        {
            try
            {
                var ok = await _repository.SetOrderItemVersion(
                    request.SaleYear, request.Section, request.DocNumber, request.ItemProd, request.Version);
                return ok
                    ? new ResultDto(true, $"ورژن {request.Version} برای این سفارش انتخاب شد.")
                    : new ResultDto("این ورژن برای این کد کالا وجود ندارد.");
            }
            catch (Exception ex)
            {
                return new ResultDto("خطا در تغییر ورژن: " + ex.Message);
            }
        }
    }
}
