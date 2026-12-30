using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.Technology;

namespace OffsetPlaning.Application.Services.Technology.Queries
{
    public class GetTechnologySettingsQuery : IRequest<TechnologySettingsDto>
    {
    }

    public class GetTechnologySettingsQueryHandler : IRequestHandler<GetTechnologySettingsQuery, TechnologySettingsDto>
    {
        private readonly ITechnologySettingRepository _repository;

        public GetTechnologySettingsQueryHandler(ITechnologySettingRepository repository)
        {
            _repository = repository;
        }

        public Task<TechnologySettingsDto> Handle(GetTechnologySettingsQuery request, CancellationToken cancellationToken)
            => _repository.GetSettings();
    }
}
