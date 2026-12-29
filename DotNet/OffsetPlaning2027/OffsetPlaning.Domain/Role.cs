namespace OffsetPlaning.Domain
{
    public class Role
    {
        public string RoleId { get; set; } = string.Empty;
        public string? Description { get; set; }
        public DateTime CreateDate { get; set; } = DateTime.Now;
        public string CreateDateShow { get; set; } = string.Empty;
        public bool Active { get; set; } = true;

        public ICollection<Admin> Admins { get; set; } = new List<Admin>();
        public ICollection<RoleAction> RoleActions { get; set; } = new List<RoleAction>();
    }
}
