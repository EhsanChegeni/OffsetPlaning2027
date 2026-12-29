namespace OffsetPlaning.Dto.Role
{
    public class ListAdminDto
    {
        public string RoleId { get; set; } = string.Empty;
        public string? Description { get; set; }
        public string CreateDateShow { get; set; } = string.Empty;
        public bool Active { get; set; }
    }
}
