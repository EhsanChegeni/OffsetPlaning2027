namespace OffsetPlaning.Dto.Admin
{
    public class SpGetErpUsersDto
    {
        public int UserId { get; set; }
        public string? FirstName { get; set; }
        public string? LastName { get; set; }
        public int? CostCenterId { get; set; }
        public string? BirthDate { get; set; }
        public string? ExitDate { get; set; }
        public int? SexId { get; set; }
        public string? SexName { get; set; }
        public int? JobId { get; set; }
        public string? JobName { get; set; }
        public string? CostCenterName { get; set; }
        public bool IsActive { get; set; }
    }
}
