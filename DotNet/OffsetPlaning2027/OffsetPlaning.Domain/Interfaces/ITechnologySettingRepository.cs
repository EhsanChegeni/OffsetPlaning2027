using OffsetPlaning.Dto.Technology;

namespace OffsetPlaning.Domain.Interfaces
{
    public interface ITechnologySettingRepository
    {
        Task<TechnologySettingsDto> GetSettings();
        Task SaveSettings(TechnologySettingsDto settings);
    }
}
