using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Components;
using Microsoft.JSInterop;
using OffsetPlaning.Application.Services.Technology.Commands;
using OffsetPlaning.Application.Services.Technology.Queries;
using OffsetPlaning.Dto.Technology;
using OffsetPlaning.Services.Notifications;

namespace OffsetPlaning.Components.Pages.Settings
{
    [Authorize]
    public partial class Technology
    {
        [Inject] public IJSRuntime JS { get; set; } = default!;
        [Inject] public IToastService Toast { get; set; } = default!;

        protected override string PageUrl => "/Settings/Technology";

        public TechnologySettingsDto? Settings { get; set; }
        public int? SelectedProcessId { get; set; }
        public string ActiveTab { get; set; } = "processes";
        public bool Loading { get; set; }
        public bool Saving { get; set; }

        public TechnologyProcessDto? SelectedProcess =>
            Settings?.Processes.FirstOrDefault(p => p.ProductProcessId == SelectedProcessId);

        public static readonly (string Value, string Label)[] OrderFields =
        {
            ("Always", "همیشه (بدون شرط)"),
            ("ColorQty", "تعداد رنگ (ColorQty)"),
            ("IdPrint", "کارت چاپ (IdPrint)"),
            ("DownColor", "رنگ پشت (DownColor)"),
            ("LocalVarnished", "ورنی موضعی (LocalVarnished)"),
            ("Uv", "یووی (Uv)"),
            ("UVPrint", "یووی هایبرید (UVPrint)"),
            ("LocalUV", "یووی موضعی (LocalUV)"),
            ("Inlay", "طلاکوب (Inlay)"),
            ("Silver", "نقره‌کوب (Silver)"),
            ("FittingBox", "جعبه مونتاژی (FittingBox)"),
            ("Windowich", "ویندوپچ (Windowich)"),
            ("JointTypeId", "نوع اتصال (JointTypeId)"),
            ("OrderDot", "کد دایکات (OrderDot)"),
            ("LengthSheet", "طول شیت (LengthSheet)"),
            ("CountItem", "تعداد ردیف‌های سفارش (CountItem)"),
            ("CountProduct", "تعداد محصولات انتخابی (CountProduct)")
        };

        public static readonly (string Value, string Label)[] Operators =
        {
            ("always", "همیشه"),
            ("=", "مساوی (=)"),
            ("<>", "نامساوی (<> )"),
            (">", "بزرگ‌تر (>)"),
            (">=", "بزرگ‌تر یا مساوی (>=)"),
            ("<", "کوچک‌تر (<)"),
            ("<=", "کوچک‌تر یا مساوی (<=)"),
            ("hasValue", "مقدار دارد"),
            ("isNull", "خالی است")
        };

        protected override async Task OnInitializedAsync()
        {
            await base.OnInitializedAsync();
            if (!IsAuthorized) return;
            await Load();
        }

        public async Task Load()
        {
            Loading = true;
            try
            {
                Settings = await Mediator.Send(new GetTechnologySettingsQuery());
                if (SelectedProcessId == null || Settings.Processes.All(p => p.ProductProcessId != SelectedProcessId))
                    SelectedProcessId = Settings.Processes.FirstOrDefault()?.ProductProcessId;
            }
            catch (Exception ex)
            {
                Toast.Error("خطا در خواندن تنظیمات: " + ex.Message);
            }
            finally
            {
                Loading = false;
                await RefreshIconsAsync();
            }
        }

        public async Task Save()
        {
            if (Settings == null || Saving) return;
            Saving = true;
            try
            {
                var result = await Mediator.Send(new SaveTechnologySettingsCommand(Settings));
                if (result.Status)
                {
                    Toast.Success(result.Message ?? "تنظیمات ذخیره شد.");
                    await Load();
                }
                else
                {
                    Toast.Error(result.Message ?? "خطا در ذخیرهٔ تنظیمات");
                }
            }
            catch (Exception ex)
            {
                Toast.Error("خطا در ذخیرهٔ تنظیمات: " + ex.Message);
            }
            finally
            {
                Saving = false;
                await RefreshIconsAsync();
            }
        }

        public void SelectProcess(int processId)
        {
            SelectedProcessId = processId;
            ActiveTab = "details";
        }

        public void AddStep()
        {
            if (Settings == null) return;
            Settings.Steps.Add(new TechnologyStepDto
            {
                ProductStepId = Settings.Steps.Count == 0 ? -1 : (Settings.Steps.Min(s => s.ProductStepId) <= 0 ? Settings.Steps.Min(s => s.ProductStepId) - 1 : -1),
                ProductStepName = "مرحله جدید",
                Active = true
            });
        }

        public void RemoveStep(TechnologyStepDto step)
        {
            if (Settings == null) return;
            if (Settings.Processes.Any(p => p.ProductStepId == step.ProductStepId))
            {
                Toast.Warning("این مرحله به یک یا چند فرآیند اختصاص دارد؛ ابتدا فرآیندها را به مرحلهٔ دیگری منتقل کنید.");
                return;
            }
            Settings.Steps.Remove(step);
        }

        public void AddCondition()
        {
            var process = SelectedProcess;
            if (process == null) return;
            var nextGroup = process.Conditions.Count == 0 ? 1 : process.Conditions.Max(c => c.GroupNo) + 1;
            process.Conditions.Add(new TechnologyConditionDto
            {
                ProductProcessId = process.ProductProcessId,
                GroupNo = nextGroup,
                OrderField = "ColorQty",
                Operator = ">=",
                Value = "1"
            });
        }

        public void RemoveCondition(TechnologyConditionDto condition)
        {
            SelectedProcess?.Conditions.Remove(condition);
        }

        public void AddMachine()
        {
            var process = SelectedProcess;
            if (process == null) return;
            var used = process.Machines.Select(m => m.MachineId).ToHashSet(StringComparer.OrdinalIgnoreCase);
            var next = Settings?.AvailableMachines.FirstOrDefault(m => !used.Contains(m.MachineId));
            if (next == null) return;
            process.Machines.Add(new TechnologyProcessMachineDto
            {
                ProductProcessId = process.ProductProcessId,
                MachineId = next.MachineId,
                MachineName = next.MachineName,
                Priority = process.Machines.Count + 1
            });
        }

        public void RemoveMachine(TechnologyProcessMachineDto machine)
        {
            SelectedProcess?.Machines.Remove(machine);
        }

        private async Task RefreshIconsAsync()
        {
            try
            {
                await JS.InvokeVoidAsync("offsetApp.refreshIcons");
            }
            catch { }
        }
    }
}
