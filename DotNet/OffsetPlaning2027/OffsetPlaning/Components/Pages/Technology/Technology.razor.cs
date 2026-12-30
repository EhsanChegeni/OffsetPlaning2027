using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Components;
using Microsoft.AspNetCore.Components.Web;
using Microsoft.JSInterop;
using OffsetPlaning.Application.Services.Order.Queries;
using OffsetPlaning.Application.Services.Technology.Commands;
using OffsetPlaning.Application.Services.Technology.Queries;
using OffsetPlaning.Dto.Technology;
using OffsetPlaning.Services.Notifications;

namespace OffsetPlaning.Components.Pages.Technology
{
    [Authorize]
    public partial class Technology
    {
        [Inject] public IJSRuntime JS { get; set; } = default!;
        [Inject] public IToastService Toast { get; set; } = default!;

        protected override string PageUrl => "/Technology";

        [SupplyParameterFromQuery(Name = "year")] public int? QueryYear { get; set; }
        [SupplyParameterFromQuery(Name = "doc")] public int? QueryDoc { get; set; }
        [SupplyParameterFromQuery(Name = "item")] public string? QueryItem { get; set; }

        public int SaleYearInput { get; set; }
        public int DocNumberInput { get; set; }
        public OrderTechnologyDto? Order { get; set; }
        public OrderTechnologyItemDto? SelectedItem { get; set; }
        public int PreviewVersion { get; set; }
        public List<OrderTechnologyRowDto> Rows { get; set; } = new();
        public bool Loading { get; set; }
        public bool LoadingRows { get; set; }
        public bool Saving { get; set; }
        public bool SavingVersion { get; set; }
        public bool Dirty { get; set; }
        public bool HasSearched { get; set; }
        public int AddProcessId { get; set; }
        public string AddMachineId { get; set; } = string.Empty;

        public List<TechnologyProcessMachineOptionDto> AddMachineOptions
        {
            get
            {
                if (Order == null) return new();
                var list = Order.ProcessMachines.Where(m => m.ProductProcessId == AddProcessId).ToList();
                if (list.Count > 0) return list;
                return Order.Machines
                    .Select(m => new TechnologyProcessMachineOptionDto
                    {
                        ProductProcessId = AddProcessId,
                        MachineId = m.MachineId,
                        MachineName = m.MachineName
                    })
                    .ToList();
            }
        }

        public bool IsPreviewDifferent => SelectedItem != null && PreviewVersion > 0 && PreviewVersion != SelectedItem.Version;

        protected override async Task OnInitializedAsync()
        {
            await base.OnInitializedAsync();
            if (!IsAuthorized) return;

            try
            {
                SaleYearInput = await Mediator.Send(new GetDefaultSaleYearQuery());
            }
            catch
            {
                SaleYearInput = 1405;
            }

            if (QueryDoc.HasValue && QueryDoc.Value > 0)
            {
                if (QueryYear.HasValue && QueryYear.Value > 0)
                    SaleYearInput = QueryYear.Value;
                DocNumberInput = QueryDoc.Value;
                await LoadOrder(QueryItem);
            }
        }

        public async Task OnSearch()
        {
            await LoadOrder(null);
        }

        public async Task OnDocKeyDown(KeyboardEventArgs e)
        {
            if (e.Key == "Enter") await OnSearch();
        }

        private async Task LoadOrder(string? selectItemProd)
        {
            if (SaleYearInput <= 0 || DocNumberInput <= 0)
            {
                Toast.Warning("سال مالی و شماره سفارش را وارد کنید.");
                return;
            }

            Loading = true;
            HasSearched = true;
            Order = null;
            SelectedItem = null;
            Rows = new();
            Dirty = false;
            try
            {
                var order = await Mediator.Send(new GetOrderTechnologyQuery(SaleYearInput, 2, DocNumberInput));
                Order = order;
                if (order == null)
                {
                    Toast.Warning("سفارش با این شماره پیدا نشد.");
                    return;
                }

                if (order.Items.Count == 0)
                {
                    return;
                }

                SelectedItem = !string.IsNullOrWhiteSpace(selectItemProd)
                    ? order.Items.FirstOrDefault(i => string.Equals(i.ItemProd.Trim(), selectItemProd.Trim(), StringComparison.OrdinalIgnoreCase))
                    : null;
                SelectedItem ??= order.Items.FirstOrDefault();
                if (SelectedItem != null)
                {
                    PreviewVersion = SelectedItem.Version;
                    Rows = SelectedItem.Rows.Select(CloneRow).ToList();
                    ResetAddSelection();
                }
            }
            catch (Exception ex)
            {
                Toast.Error("خطا در خواندن تکنولوژی ساخت: " + ex.Message);
            }
            finally
            {
                Loading = false;
                await RefreshIconsAsync();
            }
        }

        public void SelectItem(OrderTechnologyItemDto item)
        {
            SelectedItem = item;
            PreviewVersion = item.Version;
            Rows = item.Rows.Select(CloneRow).ToList();
            Dirty = false;
            ResetAddSelection();
        }

        public async Task OnVersionChanged(ChangeEventArgs e)
        {
            if (!int.TryParse(e.Value?.ToString(), out var version) || version <= 0) return;
            PreviewVersion = version;
            await LoadRowsForVersion();
        }

        private async Task LoadRowsForVersion()
        {
            if (SelectedItem == null || Order == null) return;
            LoadingRows = true;
            Dirty = false;
            try
            {
                var rows = await Mediator.Send(new GetTechnologyItemRowsQuery(Order.Section, SelectedItem.ItemProd, PreviewVersion));
                Rows = rows.Select(CloneRow).ToList();
            }
            catch (Exception ex)
            {
                Toast.Error("خطا در خواندن ردیف‌های ورژن: " + ex.Message);
            }
            finally
            {
                LoadingRows = false;
                await RefreshIconsAsync();
            }
        }

        public async Task ApplyVersion()
        {
            if (SelectedItem == null || Order == null || !IsPreviewDifferent || SavingVersion) return;
            SavingVersion = true;
            try
            {
                var result = await Mediator.Send(new SetOrderTechnologyVersionCommand(
                    Order.SaleYear, Order.Section, Order.DocNumber, SelectedItem.ItemProd, PreviewVersion));
                if (result.Status)
                {
                    SelectedItem.Version = PreviewVersion;
                    Toast.Success(result.Message);
                }
                else
                {
                    Toast.Error(result.Message);
                }
            }
            catch (Exception ex)
            {
                Toast.Error("خطا در تغییر ورژن: " + ex.Message);
            }
            finally
            {
                SavingVersion = false;
                await RefreshIconsAsync();
            }
        }

        private void ResetAddSelection()
        {
            if (Order == null) return;
            if (AddProcessId <= 0 || Order.Processes.All(p => p.ProductProcessId != AddProcessId))
                AddProcessId = Order.Processes.FirstOrDefault()?.ProductProcessId ?? 0;
            AddMachineId = AddMachineOptions.FirstOrDefault()?.MachineId ?? string.Empty;
        }

        public void OnAddProcessChanged()
        {
            AddMachineId = AddMachineOptions.FirstOrDefault()?.MachineId ?? string.Empty;
        }

        public void AddRow()
        {
            if (SelectedItem == null) return;
            if (AddProcessId <= 0 || string.IsNullOrWhiteSpace(AddMachineId))
            {
                Toast.Warning("فرآیند و دستگاه را انتخاب کنید.");
                return;
            }

            if (Rows.Any(r => r.ProductProcessId == AddProcessId
                              && string.Equals(r.MachineId.Trim(), AddMachineId.Trim(), StringComparison.OrdinalIgnoreCase)))
            {
                Toast.Warning("این فرآیند با این دستگاه قبلاً در لیست وجود دارد.");
                return;
            }

            var process = Order?.Processes.FirstOrDefault(p => p.ProductProcessId == AddProcessId);
            var machine = AddMachineOptions.FirstOrDefault(m => string.Equals(m.MachineId, AddMachineId, StringComparison.OrdinalIgnoreCase));
            Rows.Add(new OrderTechnologyRowDto
            {
                ProductProcessId = AddProcessId,
                ProcessName = process?.ProcessName,
                ProductStepId = process?.ProductStepId,
                StepName = process?.StepName,
                MachineId = AddMachineId.Trim(),
                MachineName = machine?.MachineName
            });
            Dirty = true;
        }

        public void MoveUp(int index)
        {
            if (index <= 0 || index >= Rows.Count) return;
            (Rows[index - 1], Rows[index]) = (Rows[index], Rows[index - 1]);
            Dirty = true;
        }

        public void MoveDown(int index)
        {
            if (index < 0 || index >= Rows.Count - 1) return;
            (Rows[index + 1], Rows[index]) = (Rows[index], Rows[index + 1]);
            Dirty = true;
        }

        public void RemoveRow(int index)
        {
            if (index < 0 || index >= Rows.Count) return;
            Rows.RemoveAt(index);
            Dirty = true;
        }

        public async Task Save()
        {
            if (SelectedItem == null || Order == null || Saving) return;
            if (Rows.Count == 0)
            {
                Toast.Warning("حداقل یک ردیف برای تکنولوژی ساخت لازم است.");
                return;
            }

            Saving = true;
            try
            {
                var payload = Rows.Select((r, i) => new OrderTechnologyRowDto
                {
                    Priority = i,
                    ProductProcessId = r.ProductProcessId,
                    ProcessName = r.ProcessName,
                    ProductStepId = r.ProductStepId,
                    StepName = r.StepName,
                    MachineId = r.MachineId
                }).ToList();

                var result = await Mediator.Send(new SaveOrderTechnologyCommand(
                    Order.SaleYear, Order.Section, Order.DocNumber, SelectedItem.ItemProd, payload));

                if (result.Status)
                {
                    var itemProd = SelectedItem.ItemProd;
                    Toast.Success(result.Message);
                    await ReloadOrder(itemProd);
                }
                else
                {
                    Toast.Error(result.Message);
                }
            }
            catch (Exception ex)
            {
                Toast.Error("خطا در ذخیرهٔ تکنولوژی ساخت: " + ex.Message);
            }
            finally
            {
                Saving = false;
                await RefreshIconsAsync();
            }
        }

        private async Task ReloadOrder(string? selectItemProd)
        {
            var order = await Mediator.Send(new GetOrderTechnologyQuery(SaleYearInput, 2, DocNumberInput));
            Order = order;
            if (order == null)
            {
                SelectedItem = null;
                Rows = new();
                return;
            }

            SelectedItem = !string.IsNullOrWhiteSpace(selectItemProd)
                ? order.Items.FirstOrDefault(i => string.Equals(i.ItemProd.Trim(), selectItemProd.Trim(), StringComparison.OrdinalIgnoreCase))
                : null;
            SelectedItem ??= order.Items.FirstOrDefault();
            if (SelectedItem != null)
            {
                PreviewVersion = SelectedItem.Version;
                Rows = SelectedItem.Rows.Select(CloneRow).ToList();
                ResetAddSelection();
            }
            Dirty = false;
        }

        private static OrderTechnologyRowDto CloneRow(OrderTechnologyRowDto row)
        {
            return new OrderTechnologyRowDto
            {
                Priority = row.Priority,
                ProductProcessId = row.ProductProcessId,
                ProcessName = row.ProcessName,
                ProductStepId = row.ProductStepId,
                StepName = row.StepName,
                MachineId = row.MachineId,
                NextProductProcessId = row.NextProductProcessId,
                MachineName = row.MachineName
            };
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
