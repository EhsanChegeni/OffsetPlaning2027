namespace OffsetPlaning.Dto.Admin
{
    public class ListDto
    {
        public int AdminId { get; set; }
        public string RoleId { get; set; } = string.Empty;
        public string Username { get; set; } = string.Empty;
        public string Name { get; set; } = string.Empty;
        public string Lastname { get; set; } = string.Empty;
        public string? Mobile { get; set; }
        public string EnterDateShow { get; set; } = string.Empty;
        public bool Active { get; set; }
        public int TotalItem { get; set; }
    }
}
