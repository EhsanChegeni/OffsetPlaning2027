using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Components;
using OffsetPlaning.Application.Services.Role.Commands;
using OffsetPlaning.Application.Services.Role.Queries;
using OffsetPlaning.Application.Services.RoleAction.Queries;
using OffsetPlaning.Dto;

namespace OffsetPlaning.Components.Pages.Admin
{
    [Authorize]
    public partial class Role
    {
        protected override string PageUrl => "/Role/List";
        [Inject] public IMediator Mediator { get; set; } = default!;
        public IReadOnlyList<Dto.Role.ListAdminDto>? Roles { get; set; }
        public Dto.Role.AddDto NewRole { get; set; } = new();
        public Dto.Role.GetDto RoleSelected { get; set; } = new();

        public Shared.Modal.DialogModal NewModal { get; set; } = default!;
        public Shared.Modal.DialogModal EditModal { get; set; } = default!;
        public Shared.Modal.DialogModal RoleActionsModal { get; set; } = default!;
        public Shared.Modal.DeleteModal DeleteModal { get; set; } = default!;
        public List<Dto.RoleAction.SpRoleActionsDto>? RoleActions { get; set; }
        public List<Dto.RoleAction.SpRoleActionsDto>? SelectedRoleActions { get; set; }
        public Dto.MessageDto? Message { get; set; }
        public string CurrentTabModal { get; set; } = "Actions";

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
            Message = null;
            var result = await Mediator.Send(new AddCommand(NewRole));
            if (!result.Status)
            {
                Message = new MessageDto(result.Message);
                return;
            }
            NewModal.ShowModal(false);
            Message = new MessageDto(MessageStatus.success, result.Message);
            await List();
        }

        public async Task Get(string? roleId)
        {
            if (String.IsNullOrEmpty(roleId)) return;
            Message = null;
            RoleSelected = await Mediator.Send(new GetQuery(roleId));
            if (RoleSelected == null || String.IsNullOrEmpty(RoleSelected.RoleId))
            {
                Message = new MessageDto("نقش پیدا نشد");
                RoleSelected = new();
                return;
            }
            EditModal.ShowModal(true);
        }

        public async Task Update()
        {
            Message = null;
            var result = await Mediator.Send(new UpdateCommand(RoleSelected));
            if (result.Status == MessageStatus.danger)
            {
                Message = result;
                return;
            }
            EditModal.ShowModal(false);
            Message = result;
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
            Message = null;
            var result = await Mediator.Send(new DeleteCommand(DeleteId));
            Message = result;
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
            Message = null;
            if (String.IsNullOrEmpty(SelectedRoleId)) return;
            var result = await Mediator.Send(
                new Application.Services.RoleAction.Commands.UpdateCommand(SelectedRoleId, SelectedRoleActions));
            Message = result;
            RoleActionsModal.ShowModal(false);
        }
    }
}
