using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto;
using OffsetPlaning.Dto.Technology;

namespace OffsetPlaning.Application.Services.Technology.Commands
{
    public class SaveOrderTechnologyCommand : IRequest<ResultDto>
    {
        public int SaleYear { get; set; }
        public int Section { get; set; }
        public int DocNumber { get; set; }
        public string ItemProd { get; set; } = string.Empty;
        public List<OrderTechnologyRowDto> Rows { get; set; } = new();

        public SaveOrderTechnologyCommand(int saleYear, int section, int docNumber, string itemProd, List<OrderTechnologyRowDto> rows)
        {
            SaleYear = saleYear;
            Section = section;
            DocNumber = docNumber;
            ItemProd = itemProd;
            Rows = rows;
        }
    }

    public class SaveOrderTechnologyCommandHandler : IRequestHandler<SaveOrderTechnologyCommand, ResultDto>
    {
        private readonly ITechnologyRepository _repository;

        public SaveOrderTechnologyCommandHandler(ITechnologyRepository repository)
        {
            _repository = repository;
        }

        public async Task<ResultDto> Handle(SaveOrderTechnologyCommand request, CancellationToken cancellationToken)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(request.ItemProd))
                    return new ResultDto("کد کالا مشخص نیست.");
                if (request.Rows.Count == 0)
                    return new ResultDto("حداقل یک ردیف برای تکنولوژی ساخت لازم است.");
                if (request.Rows.Any(r => r.ProductProcessId <= 0 || string.IsNullOrWhiteSpace(r.MachineId)))
                    return new ResultDto("فرآیند و دستگاه همهٔ ردیف‌ها باید مشخص باشند.");

                var version = await _repository.SaveItemTechnology(
                    request.SaleYear, request.Section, request.DocNumber, request.ItemProd, request.Rows);
                return new ResultDto(true, $"تکنولوژی ساخت ذخیره شد (ورژن {version}).", version);
            }
            catch (InvalidOperationException ex)
            {
                return new ResultDto(ex.Message);
            }
            catch (Exception ex)
            {
                return new ResultDto("خطا در ذخیرهٔ تکنولوژی ساخت: " + ex.Message);
            }
        }
    }
}
