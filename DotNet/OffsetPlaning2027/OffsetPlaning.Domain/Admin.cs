namespace OffsetPlaning.Domain
{
    public class Admin
    {
        public int AdminId { get; set; }
        public string RoleId { get; set; } = string.Empty;
        public string Username { get; set; } = string.Empty;
        public string? Password { get; set; }
        public string Name { get; set; } = string.Empty;
        public string Lastname { get; set; } = string.Empty;
        public string? Mobile { get; set; }
        public DateTime EnterDate { get; set; } = DateTime.Now;
        public string EnterDateShow { get; set; } = string.Empty;
        public bool Active { get; set; } = true;

        public virtual Role? Role { get; set; }
    }
}
