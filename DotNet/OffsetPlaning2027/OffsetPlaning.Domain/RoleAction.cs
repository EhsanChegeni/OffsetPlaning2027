namespace OffsetPlaning.Domain
{
    public class RoleAction
    {
        public string RoleId { get; set; } = string.Empty;
        public string ActionId { get; set; } = string.Empty;

        public virtual Role? Role { get; set; }
        public virtual Action? Action { get; set; }
    }
}
