namespace OffsetPlaning.Dto.Admin
{
    public class GetDto
    {
        public int AdminId { get; set; }
        public string? Name { get; set; }
        public string? Lastname { get; set; }
        public string RoleId { get; set; } = string.Empty;
        public string? Password { get; set; }
        public bool Active { get; set; }
    }
}
