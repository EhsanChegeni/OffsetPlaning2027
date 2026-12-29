namespace OffsetPlaning.Dto.RoleAction
{
    public class SpRoleActionsDto
    {
        public string ActionId { get; set; } = string.Empty;
        public string ActionTypeName { get; set; } = string.Empty;
        public string Name { get; set; } = string.Empty;
        public string? Link { get; set; }
        public bool Access { get; set; }
    }
}
