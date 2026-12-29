namespace OffsetPlaning.Dto.Admin
{
    public class ListParameter
    {
        public string? Username { get; set; }
        public string? Name { get; set; }
        public int Active { get; set; } = 2;
        public int CurrentRow { get; set; } = 0;
        public int PageSize { get; set; } = 20;
    }
}
