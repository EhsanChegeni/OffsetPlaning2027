using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Components;
using OffsetPlaning.Application.Services.Role.Commands;
using OffsetPlaning.Application.Services.Role.Queries;
using OffsetPlaning.Application.Services.RoleAction.Queries;
using OffsetPlaning.Dto;
using OffsetPlaning.Services.Notifications;

namespace OffsetPlaning.Components.Pages.Admin
{
    [Authorize]
    public partial class Role
    {
        protected override string PageUrl => "/Role/List";
        [Inject] public IMediator Mediator { get; set; } = default!;
        [Inject] public IToastService Toast { get; set; } = default!;
        public IReadOnlyList<Dto.Role.ListAdminDto>? Roles { get; set; }
        public Dto.Role.AddDto NewRole { get; set; } = new();
        public Dto.Role.GetDto RoleSelected { get; set; } = new();

        public Shared.Modal.DialogModal NewModal { get; set; } = default!;
        public Shared.Modal.DialogModal EditModal { get; set; } = default!;
        public Shared.Modal.DialogModal RoleActionsModal { get; set; } = default!;
        public Shared.Modal.DeleteModal DeleteModal { get; set; } = default!;
        public List<Dto.RoleAction.SpRoleActionsDto>? RoleActions { get; set; }
        public List<Dto.RoleAction.SpRoleActionsDto>? SelectedRoleActions { get; set; }        public string CurrentTabModal { get; set; } = "Actions";

        protected override async Task OnInitializedAsync()
        {
            await base.OnInitializedAsync();
            await List();
        }

        public async Task List()
        {
            Roles = await Mediator.Send(new ListAdminQuery());
        }

        public async Task New()
        {
            var result = await Mediator.Send(new AddCommand(NewRole));
            if (!result.Status)
            {
                Notify(result);
                return;
            }
            NewModal.ShowModal(false);
            Notify(result);
            await List();
        }

        public async Task Get(string? roleId)
        {
            if (String.IsNullOrEmpty(roleId)) return;
            RoleSelected = await Mediator.Send(new GetQuery(roleId));
            if (RoleSelected == null || String.IsNullOrEmpty(RoleSelected.RoleId))
            {
                Toast.Error("نقش پیدا نشد");
                RoleSelected = new();
                return;
            }
            EditModal.ShowModal(true);
        }

        public async Task Update()
        {
            var result = await Mediator.Send(new UpdateCommand(RoleSelected));
            if (result.Status == MessageStatus.danger)
            {
                Notify(result);
                return;
            }
            EditModal.ShowModal(false);
            Notify(result);
            RoleSelected = new();
            await List();
        }

        public string? DeleteId { get; set; }

        public void ShowDeleteModal(string? deleteId)
        {
            if (String.IsNullOrEmpty(deleteId)) return;
            DeleteId = deleteId;
            DeleteModal.Show();
        }

        public async Task OnConfirmDelete(bool confirm)
        {
            if (!confirm)
            {
                DeleteId = null;
                return;
            }
            if (String.IsNullOrEmpty(DeleteId)) return;
            var result = await Mediator.Send(new DeleteCommand(DeleteId));
            Notify(result);
            await List();
        }

        public string? SelectedRoleId { get; set; }

        public async Task ShowRoleActionsModal(string? roleId)
        {
            if (String.IsNullOrEmpty(roleId)) return;
            RoleActions = await Mediator.Send(new SpRoleActionsQuery(roleId));
            if (RoleActions != null && RoleActions.Any())
                SelectedRoleActions = RoleActions.Where(p => p.Access).ToList();
            else
                SelectedRoleActions = new();
            CurrentTabModal = "Actions";
            RoleActionsModal.ShowModal(true);
            SelectedRoleId = roleId;
        }

        public void RemoveAction(Dto.RoleAction.SpRoleActionsDto action)
        {
            if (SelectedRoleActions == null || !SelectedRoleActions.Any()) return;
            SelectedRoleActions.Remove(action);
        }

        public void AddAction(Dto.RoleAction.SpRoleActionsDto action)
        {
            SelectedRoleActions ??= new();
            SelectedRoleActions.Add(action);
        }

        public async Task UpdateRoleActions()
        {
            if (String.IsNullOrEmpty(SelectedRoleId)) return;
            var result = await Mediator.Send(
                new Application.Services.RoleAction.Commands.UpdateCommand(SelectedRoleId, SelectedRoleActions));
            Notify(result);
            RoleActionsModal.ShowModal(false);
        }

        private void Notify(ResultDto result)
        {
            if (result.Status) Toast.Success(result.Message);
            else Toast.Error(result.Message);
        }

        private void Notify(MessageDto result)
        {
            if (result.Status == MessageStatus.success) Toast.Success(result.Message);
            else if (result.Status == MessageStatus.warning) Toast.Warning(result.Message);
            else Toast.Error(result.Message);
        }
    }
}
