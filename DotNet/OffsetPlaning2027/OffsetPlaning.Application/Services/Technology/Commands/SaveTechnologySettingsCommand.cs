using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto;
using OffsetPlaning.Dto.Technology;

namespace OffsetPlaning.Application.Services.Technology.Commands
{
    public class SaveTechnologySettingsCommand : IRequest<ResultDto>
    {
        public TechnologySettingsDto Settings { get; set; } = new();

        public SaveTechnologySettingsCommand(TechnologySettingsDto settings)
        {
            Settings = settings;
        }
    }

    public class SaveTechnologySettingsCommandHandler : IRequestHandler<SaveTechnologySettingsCommand, ResultDto>
    {
        private readonly ITechnologySettingRepository _repository;

        public SaveTechnologySettingsCommandHandler(ITechnologySettingRepository repository)
        {
            _repository = repository;
        }

        public async Task<ResultDto> Handle(SaveTechnologySettingsCommand request, CancellationToken cancellationToken)
        {
            try
            {
                await _repository.SaveSettings(request.Settings);
                return new ResultDto(true, "تنظیمات تکنولوژی ساخت ذخیره شد.");
            }
            catch (InvalidOperationException ex)
            {
                return new ResultDto(ex.Message);
            }
            catch (Exception ex)
            {
                return new ResultDto("خطا در ذخیرهٔ تنظیمات: " + ex.Message);
            }
        }
    }
}
